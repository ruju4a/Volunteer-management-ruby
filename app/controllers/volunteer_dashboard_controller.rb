# frozen_string_literal: true

class VolunteerDashboardController < ApplicationController
  layout "volunteer_dashboard"
  before_action :require_login
  before_action :require_volunteer

  # GET /volunteer_dashboard
  def index
    @open_events = Event.open.order(:event_date)
    @assignment_by_event_id = current_user.volunteer_assignments.index_by(&:event_id)
  end
end
