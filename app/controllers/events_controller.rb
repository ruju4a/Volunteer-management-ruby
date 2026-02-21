# frozen_string_literal: true

class EventsController < ApplicationController
  before_action :require_login
  before_action :require_admin, except: %i[index show]
  before_action :set_events, only: :index
  before_action :set_event, only: %i[show edit update destroy]

  # GET /events
  def index
  end

  # GET /events/1
  def show
  end

  # GET /events/new
  def new
    @event = Event.new
  end

  # GET /events/1/edit
  def edit
  end

  # POST /events
  def create
    @event = Event.new(event_params)
    if @event.save
      redirect_to @event, notice: "Event was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /events/1
  def update
    if @event.update(event_params)
      redirect_to @event, notice: "Event was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /events/1
  def destroy
    @event.destroy
    redirect_to events_url, notice: "Event was successfully removed."
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end

  def event_params
    params.require(:event).permit(:title, :description, :location, :event_date, :start_time, :end_time, :required_volunteers, :event_status)
  end

  def set_events
    @events =
      if current_user.is_a?(Volunteer)
        Event.where.not(event_status: :completed)
             .left_outer_joins(:volunteer_assignments)
             .group("events.id")
             .having("COUNT(CASE WHEN volunteer_assignments.assignment_status = ? THEN 1 END) < events.required_volunteers",
                     VolunteerAssignment.assignment_statuses[:approved])
      else
        Event.all
      end

    if current_user.is_a?(Volunteer)
      @assignment_by_event_id = current_user.volunteer_assignments.index_by(&:event_id)
    end
  end
end
