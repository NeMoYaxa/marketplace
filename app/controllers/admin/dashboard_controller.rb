module Admin
  class DashboardController < BaseController
    def index
      @users = User.order(created_at: :desc).page(params[:users_page]).per(20)
      @listings = Listing.with_attached_images
                         .includes(:user, :category)
                         .order(created_at: :desc)
                         .page(params[:listings_page])
                         .per(20)
      @categories = Category.includes(:parent).order(:position, :name)
    end
  end
end
