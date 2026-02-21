# frozen_string_literal: true

class AssignmentsController < ApplicationController
  before_action :require_login
  before_action :require_admin, only: %i[edit update destroy event_requests]
  before_action :set_assignment, only: %i[show edit update destroy]
  before_action :authorize_assignment_access, only: %i[show edit update destroy]
  before_action :require_volunteer, only: [:withdraw]

  # GET /assignments
  def index
    if current_user.is_a?(Admin)
      @events_by_status = {
        open: Event.open.order(:event_date),
        full: Event.full.order(:event_date),
        completed: Event.completed.order(event_date: :desc)
      }
      @assignments_by_status = {
        pending: VolunteerAssignment.pending.includes(:event, :volunteer).order(created_at: :desc),
        approved: VolunteerAssignment.approved.includes(:event, :volunteer).order(updated_at: :desc),
        completed: VolunteerAssignment.completed.includes(:event, :volunteer).order(updated_at: :desc),
        cancelled: VolunteerAssignment.cancelled.includes(:event, :volunteer).order(updated_at: :desc)
      }
    else
      @assignments = current_user.volunteer_assignments.includes(:event)
    end
  end

  # GET /assignments/1
  def show
  end

  # GET /assignments/new
  def new
    @assignment = VolunteerAssignment.new
    @events = available_events_for_assignment
  end

  # GET /assignments/1/edit
  def edit
    @events = available_events_for_assignment
  end

  # POST /assignments
  def create
    @assignment = VolunteerAssignment.new(normalized_assignment_params)
    if @assignment.save
      redirect_to assignment_path(@assignment), notice: "Assignment was successfully created."
    else
      @events = available_events_for_assignment
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /assignments/1
  def update
    if @assignment.update(normalized_assignment_params)
      redirect_to post_update_path, notice: "Assignment was successfully updated."
    else
      @events = available_events_for_assignment
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /assignments/1
  def destroy
    @assignment.destroy
    redirect_to assignments_url, notice: "Assignment was successfully removed."
  end

  # GET /events/:id/assignment_requests
  def event_requests
    @event = Event.find(params[:id])
    @assignments = @event.volunteer_assignments.includes(:volunteer).order(:created_at)
    @pending_requests = @event.volunteer_assignments.pending.includes(:volunteer)
  end

  # PATCH /assignments/:id/withdraw
  def withdraw
    assignment = current_user.volunteer_assignments.find(params[:id])

    if assignment.completed? || assignment.event.completed?
      redirect_to assignments_path, alert: "Cannot withdraw from a completed event."
      return
    end

    if assignment.pending? || assignment.approved?
      assignment.update!(assignment_status: :cancelled)
      redirect_to assignments_path, notice: "Successfully withdrawn from event."
    else
      redirect_to assignments_path, alert: "Invalid withdrawal."
    end
  end

  private

  def set_assignment
    @assignment = VolunteerAssignment.find(params[:id])
  end

  def assignment_params
    params.require(:volunteer_assignment).permit(:volunteer_id, :event_id, :assignment_status, :hours_worked, :date_logged)
  end

  def normalized_assignment_params
    attrs = assignment_params
    if current_user.is_a?(Volunteer)
      # Volunteers cannot set status or hours; status stays pending unless already set
      attrs[:volunteer_id] = current_user.id
      attrs[:assignment_status] = @assignment&.assignment_status || "pending"
      attrs[:hours_worked] = nil
      attrs[:date_logged] = nil
    else
      # Admin can update any attribute, but assignment can only be completed if event is completed
      if attrs[:assignment_status] == "completed" && !@assignment.event.completed?
        attrs[:assignment_status] = @assignment.assignment_status
      end
    end
    attrs
  end

  def authorize_assignment_access
    return if current_user.is_a?(Admin)
    return if @assignment.volunteer_id == current_user.id

    redirect_to assignments_path, alert: "Access denied."
  end

  def available_events_for_assignment
    events = Event.order(:event_date)
    if current_user.is_a?(Volunteer)
      events = events.where.not(event_status: :completed)
                     .left_outer_joins(:volunteer_assignments)
                     .group("events.id")
                     .having("COUNT(CASE WHEN volunteer_assignments.assignment_status = ? THEN 1 END) < events.required_volunteers",
                             VolunteerAssignment.assignment_statuses[:approved])
    end
    events
  end

  def post_update_path
    return assignment_requests_event_path(@assignment.event) if params[:from] == "event_requests"

    assignment_path(@assignment)
  end
end
