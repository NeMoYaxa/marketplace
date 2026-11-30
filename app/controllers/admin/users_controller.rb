module Admin
  class UsersController < BaseController
    def index
      @users = User.order(created_at: :desc).page(params[:users_page]).per(20)
    end

    def toggle_block
      @user = User.find(params[:id])
      @user.toggle_block!
      flash.now[:notice] = @user.blocked? ? "Пользователь заблокирован" : "Пользователь разблокирован"

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_root_path, notice: flash.now[:notice] }
      end
    end
  end
end
