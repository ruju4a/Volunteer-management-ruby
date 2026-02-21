class ApplicationController < ActionController::Base
  VOLUNTEER_ALLOWED_ACTIONS = {
    "VolunteerDashboardController" => %w[index],
    "EventsController" => %w[index show],
    "AssignmentsController" => %w[index show create withdraw],
    "VolunteersController" => %w[show edit update destroy],
    "SessionsController" => %w[destroy]
  }.freeze

  ADMIN_ALLOWED_ACTIONS = {
    "AdminDashboardController" => %w[index edit update],
    "AdminAnalyticsController" => %w[index],
    "VolunteersController" => %w[index show new create edit update destroy],
    "EventsController" => %w[index show new create edit update destroy],
    "AssignmentsController" => %w[index show new create edit update destroy event_requests],
    "SessionsController" => %w[destroy]
  }.freeze

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user
  before_action :enforce_role_route_access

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

  private

  def enforce_role_route_access
    return if current_user.blank?

    allowed = role_allowed_actions_for(current_user)
    return if allowed.blank?

    actions = allowed[controller_name_for_policy]
    return if actions&.include?(action_name)

    redirect_to forbidden_redirect_path_for(current_user), alert: "Access denied."
  end

  def controller_name_for_policy
    self.class.name
  end

  def role_allowed_actions_for(user)
    return VOLUNTEER_ALLOWED_ACTIONS if user.is_a?(Volunteer)
    return ADMIN_ALLOWED_ACTIONS if user.is_a?(Admin)

    {}
  end

  def forbidden_redirect_path_for(user)
    user.is_a?(Admin) ? admin_dashboard_path : volunteer_dashboard_path
  end
end
