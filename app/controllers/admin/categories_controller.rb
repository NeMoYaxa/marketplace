module Admin
  class CategoriesController < BaseController
    before_action :set_category, only: %i[edit update destroy]

    def index
      @categories = Category.includes(:parent).order(:position, :name)
    end

    def new
      @category = Category.new
      load_parent_categories
    end

    def create
      @category = Category.new(category_params)
      if @category.save
        category_saved
      else
        load_parent_categories
        render_form_error(:new)
      end
    end

    def edit
      load_parent_categories
    end

    def update
      if @category.update(category_params)
        category_saved
      else
        load_parent_categories
        render_form_error(:edit)
      end
    end

    def destroy
      @category.destroy!
      flash.now[:notice] = "Категория удалена"

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_root_path, notice: flash.now[:notice] }
      end
    end

    private

    def set_category
      @category = Category.find(params[:id])
    end

    def category_params
      params.require(:category).permit(:name, :slug, :parent_id, :position)
    end

    def load_parent_categories
      @parent_categories = Category.where.not(id: @category.id).order(:position, :name)
    end

    def category_saved
      flash.now[:notice] = "Категория сохранена"
      @categories = Category.includes(:parent).order(:position, :name)

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_root_path, notice: flash.now[:notice] }
      end
    end

    def render_form_error(action)
      respond_to do |format|
        format.turbo_stream do
          render template: "admin/categories/#{action}", formats: [ :html ], status: :unprocessable_entity
        end
        format.html { render action, status: :unprocessable_entity }
      end
    end
  end
end
