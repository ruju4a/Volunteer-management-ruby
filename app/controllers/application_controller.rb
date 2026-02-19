class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user

  def require_login
    return if current_user.present?

    redirect_to login_path, alert: "Please log in first."
  end

  def current_user
    return @current_user if defined?(@current_user)

    @current_user =
      case session[:user_type]
      when "Admin"
        Admin.find_by(id: session[:user_id])
      when "Volunteer"
        Volunteer.find_by(id: session[:user_id])
      else
        nil
      end
  end

  def require_volunteer
    return if current_user.is_a?(Volunteer)

    redirect_to login_path, alert: "Volunteer access required."
  end

  def require_admin
    return if current_user.is_a?(Admin)

    redirect_to login_path, alert: "Admin access required."
  end
end
