# frozen_string_literal: true

class VolunteerDashboardController < ApplicationController
  layout "volunteer_dashboard"
  before_action :require_login
  before_action :require_volunteer

  # GET /volunteer_dashboard
  def index
    assignments_scope = current_user.volunteer_assignments.includes(:event).joins(:event)
    @current_assignments = assignments_scope
      .where(assignment_status: %i[pending approved], events: { event_status: %i[open full] })
      .order("events.event_date ASC")
    @assignment_history = assignments_scope
      .where("volunteer_assignments.assignment_status IN (?) OR events.event_status = ?",
             [
               VolunteerAssignment.assignment_statuses[:completed],
               VolunteerAssignment.assignment_statuses[:cancelled]
             ],
             Event.event_statuses[:completed])
      .order("events.event_date DESC")
  end
end
