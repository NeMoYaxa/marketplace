class ApplicationController < ActionController::Base
  allow_browser versions: :modern

  stale_when_importmap_changes

  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :prevent_blocked_user_access

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :name ])
  end

  def prevent_blocked_user_access
    return unless user_signed_in? && current_user.blocked?
    return if devise_controller? && controller_name == "sessions" && action_name == "destroy"

    if request.get? && request.path == root_path
      render "application/blocked"
    else
      redirect_to root_path
    end
  end
end
