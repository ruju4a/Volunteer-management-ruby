# frozen_string_literal: true

class AdminDashboardController < ApplicationController
  layout "admin_dashboard"
  before_action :require_login
  before_action :require_admin

  # GET /admin/dashboard
  def index
  end
end
