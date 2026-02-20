# frozen_string_literal: true

class AdminDashboardController < ApplicationController
  layout "admin_dashboard"
  before_action :require_login
  before_action :require_admin

  # GET /admin/dashboard
  def index
  end

  def edit
    @admin = current_user
  end

  def update
    @admin = current_user
    if @admin.update(admin_params)
      redirect_to admin_dashboard_path, notice: "Profile updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private
  
  def admin_params
    params.require(:admin).permit(:name, :email)
  end
end
