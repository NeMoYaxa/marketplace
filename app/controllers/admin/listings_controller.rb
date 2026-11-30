module Admin
  class ListingsController < BaseController
    def index
      @listings = Listing.with_attached_images
                         .includes(:user, :category)
                         .order(created_at: :desc)
                         .page(params[:listings_page])
                         .per(20)
    end

    def destroy
      @listing = Listing.find(params[:id])
      @listing.destroy!
      flash.now[:notice] = "Объявление удалено"

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_root_path, notice: flash.now[:notice] }
      end
    end

    def moderate
      redirect_to edit_listing_path(Listing.find(params[:id]))
    end

    def change_status
      @listing = Listing.find(params[:id])
      if params[:status].in?(Listing.statuses.keys)
        @listing.update!(status: params[:status])
        flash.now[:notice] = "Статус объявления изменён"
      else
        flash.now[:alert] = "Выберите допустимый статус"
      end

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_root_path, notice: flash.now[:notice], alert: flash.now[:alert] }
      end
    end
  end
end
