class SessionsController < ApplicationController
  before_action :require_login, only: :destroy

  def new
  end

  def create
    role = params.dig(:session, :role).to_s
    username = params.dig(:session, :username).to_s.strip
    password = params.dig(:session, :password).to_s

    user =
      case role
      when "admin"
        Admin.find_by(username: username)
      when "volunteer"
        Volunteer.find_by(username: username)
      else
        nil
      end

    if user&.authenticate(password)
      session[:user_type] = user.class.name
      session[:user_id] = user.id
      redirect_to dashboard_path_for(user), notice: "Logged in as #{user_label(user)}."
    else
      flash.now[:alert] = "Invalid credentials."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to login_path, notice: "Logged out."
  end

  private

  def user_label(user)
    if user.is_a?(Admin)
      "Admin #{user.username}"
    else
      "Volunteer #{user.username}"
    end
  end

  def dashboard_path_for(user)
    user.is_a?(Admin) ? admin_dashboard_path : volunteer_dashboard_path
  end
end
