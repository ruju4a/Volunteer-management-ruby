# frozen_string_literal: true

class AdminAnalyticsController < ApplicationController
  layout "admin_dashboard"
  before_action :require_login
  before_action :require_admin

  # GET /admin/analytics
  def index
    @date_from = params[:date_from].presence
    @date_to = params[:date_to].presence
    @event_id = params[:event_id].presence
    @volunteer_id = params[:volunteer_id].presence
    @top_n = (params[:top_n].presence || 10).to_i
    @top_n = 10 if @top_n < 1 || @top_n > 100

    base_scope = build_filtered_scope

    @volunteer_activity = volunteer_activity_summary(base_scope)
    @event_participation = event_participation_summary(base_scope)
    @top_by_hours = top_volunteers_by_hours(base_scope, @top_n)
    @top_by_events = top_volunteers_by_events(base_scope, @top_n)
    @low_participation = low_participation_volunteers(base_scope)

    @events_for_filter = Event.order(:event_date)
    @volunteers_for_filter = Volunteer.order(:full_name)
  end

  private

  def build_filtered_scope
    scope = VolunteerAssignment.completed.joins(:event)

    if @date_from.present?
      scope = scope.where(
        "COALESCE(volunteer_assignments.date_logged, events.event_date) >= ?",
        @date_from
      )
    end
    if @date_to.present?
      scope = scope.where(
        "COALESCE(volunteer_assignments.date_logged, events.event_date) <= ?",
        @date_to
      )
    end
    scope = scope.where(event_id: @event_id) if @event_id.present?
    scope = scope.where(volunteer_id: @volunteer_id) if @volunteer_id.present?

    scope
  end

  def volunteer_activity_summary(scope)
    scope
      .group(:volunteer_id)
      .select(
        "volunteer_id",
        "COUNT(*) AS events_count",
        "COALESCE(SUM(hours_worked), 0) AS total_hours"
      )
      .map do |row|
        volunteer = Volunteer.find_by(id: row.volunteer_id)
        next unless volunteer

        events_count = row.events_count.to_i
        total_hours = row.total_hours.to_f
        avg_hours = events_count.positive? ? (total_hours / events_count).round(2) : 0

        {
          volunteer: volunteer,
          events_count: events_count,
          total_hours: total_hours.round(2),
          avg_hours_per_event: avg_hours
        }
      end
      .compact
      .sort_by { |h| -h[:total_hours] }
  end

  def event_participation_summary(scope)
    scope
      .group(:event_id)
      .select(
        "event_id",
        "COUNT(*) AS volunteers_count",
        "COALESCE(SUM(hours_worked), 0) AS total_hours"
      )
      .map do |row|
        event = Event.find_by(id: row.event_id)
        next unless event

        volunteers_count = row.volunteers_count.to_i
        total_hours = row.total_hours.to_f
        avg_hours = volunteers_count.positive? ? (total_hours / volunteers_count).round(2) : 0

        {
          event: event,
          volunteers_count: volunteers_count,
          total_hours: total_hours.round(2),
          avg_hours_per_volunteer: avg_hours
        }
      end
      .compact
      .sort_by { |h| [h[:event].event_date, h[:event].title] }
  end

  def top_volunteers_by_hours(scope, n)
    scope
      .group(:volunteer_id)
      .select("volunteer_id", "COALESCE(SUM(hours_worked), 0) AS total_hours")
      .order("total_hours DESC")
      .limit(n)
      .map do |row|
        volunteer = Volunteer.find_by(id: row.volunteer_id)
        next unless volunteer

        { volunteer: volunteer, total_hours: row.total_hours.to_f.round(2) }
      end
      .compact
  end

  def top_volunteers_by_events(scope, n)
    scope
      .group(:volunteer_id)
      .select("volunteer_id", "COUNT(*) AS events_count")
      .order("events_count DESC")
      .limit(n)
      .map do |row|
        volunteer = Volunteer.find_by(id: row.volunteer_id)
        next unless volunteer

        { volunteer: volunteer, events_count: row.events_count.to_i }
      end
      .compact
  end

  def low_participation_volunteers(_scope)
    # Always use ALL completed assignments (no filters) so we list volunteers
    # who have never participated in any event, not "in this filter scope"
    volunteer_ids_with_completed = VolunteerAssignment.completed.distinct.pluck(:volunteer_id)
    Volunteer
      .where.not(id: volunteer_ids_with_completed)
      .order(:full_name)
  end
end
