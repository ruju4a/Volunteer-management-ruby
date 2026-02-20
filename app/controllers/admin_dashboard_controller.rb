# frozen_string_literal: true

class AdminDashboardController < ApplicationController
  layout "admin_dashboard"
  before_action :require_login
  before_action :require_admin

  # GET /admin/dashboard
  def index
  end

  def admin_params
    params.require(:admin).permit(:name, :email)
  end
end
