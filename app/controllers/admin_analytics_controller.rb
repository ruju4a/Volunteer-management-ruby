# frozen_string_literal: true

class AdminAnalyticsController < ApplicationController
  layout "admin_dashboard"
  before_action :require_login
  before_action :require_admin

  # GET /admin/analytics
  def index
    @filters = analytics_filter_params.to_h.symbolize_keys
    @filters[:top_by] = @filters[:top_by] == "events" ? "events" : "hours"
    @filters[:top_n] = [[@filters[:top_n].to_i, 1].max, 50].min
    @filters[:top_n] = 5 if params[:top_n].blank?

    @events_for_filter = Event.order(:event_date, :title)
    @volunteers_for_filter = Volunteer.order(:full_name)

    completed = filtered_completed_scope

    @total_completed_assignments = completed.count
    @total_completed_hours = completed.sum(:hours_worked).to_f.round(2)

    @volunteer_activity = Volunteer
      .joins(:volunteer_assignments)
      .merge(completed)
      .group("volunteers.id", "volunteers.full_name")
      .select(
        "volunteers.id AS volunteer_id",
        "volunteers.full_name AS volunteer_name",
        "COUNT(DISTINCT volunteer_assignments.event_id) AS events_count",
        "COALESCE(SUM(volunteer_assignments.hours_worked), 0) AS aggregated_hours"
      )
      .order("aggregated_hours DESC, events_count DESC, volunteer_name ASC")

    @event_participation = Event
      .joins(:volunteer_assignments)
      .merge(completed)
      .group("events.id", "events.title")
      .select(
        "events.id AS event_id",
        "events.title AS event_title",
        "COUNT(DISTINCT volunteer_assignments.volunteer_id) AS volunteer_count",
        "COALESCE(SUM(volunteer_assignments.hours_worked), 0) AS aggregated_hours"
      )
      .order("events.event_date DESC, event_title ASC")

    volunteer_rows = @volunteer_activity.to_a
    @top_volunteers =
      if @filters[:top_by] == "events"
        volunteer_rows.sort_by { |row| [-row.events_count.to_i, -row.aggregated_hours.to_f, row.volunteer_name.to_s] }
      else
        volunteer_rows.sort_by { |row| [-row.aggregated_hours.to_f, -row.events_count.to_i, row.volunteer_name.to_s] }
      end.first(@filters[:top_n])

    active_volunteer_ids = completed.distinct.pluck(:volunteer_id)
    low_scope = Volunteer.order(:full_name)
    low_scope = low_scope.where(id: @filters[:volunteer_id]) if @filters[:volunteer_id].present?
    @low_participation_volunteers = low_scope.where.not(id: active_volunteer_ids)
  end

  private

  def analytics_filter_params
    permitted = params.permit(:start_date, :end_date, :event_id, :volunteer_id, :top_by, :top_n)
    {
      start_date: parse_date(permitted[:start_date]),
      end_date: parse_date(permitted[:end_date]),
      event_id: parse_positive_int(permitted[:event_id]),
      volunteer_id: parse_positive_int(permitted[:volunteer_id]),
      top_by: permitted[:top_by],
      top_n: permitted[:top_n]
    }
  end

  def filtered_completed_scope
    scope = VolunteerAssignment.completed.joins(:event, :volunteer)
    scope = scope.where(events: { event_date: @filters[:start_date].. }) if @filters[:start_date].present?
    scope = scope.where(events: { event_date: ..@filters[:end_date] }) if @filters[:end_date].present?
    scope = scope.where(event_id: @filters[:event_id]) if @filters[:event_id].present?
    scope = scope.where(volunteer_id: @filters[:volunteer_id]) if @filters[:volunteer_id].present?
    scope
  end

  def parse_date(value)
    return nil if value.blank?

    Date.parse(value.to_s)
  rescue ArgumentError
    nil
  end

  def parse_positive_int(value)
    return nil if value.blank?

    parsed = value.to_i
    parsed.positive? ? parsed : nil
  end
end
