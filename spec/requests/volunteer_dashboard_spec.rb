# frozen_string_literal: true

require "rails_helper"

RSpec.describe "VolunteerDashboard", type: :request do
  def create_volunteer(suffix)
    Volunteer.create!(
      username: "dashboard_volunteer_#{suffix}",
      full_name: "Dashboard Volunteer #{suffix}",
      email: "dashboard_volunteer_#{suffix}@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  def create_event(suffix, attrs = {})
    Event.create!(
      {
        title: "Dashboard Event #{suffix}",
        description: "Description #{suffix}",
        location: "Location #{suffix}",
        event_date: Date.new(2026, 3, 10),
        start_time: "09:00",
        end_time: "12:00",
        required_volunteers: 4,
        event_status: :open
      }.merge(attrs)
    )
  end

  def login_volunteer(volunteer)
    post login_path, params: {
      session: {
        role: "volunteer",
        username: volunteer.username,
        password: "password123"
      }
    }
  end

  it "does not show open events list and points volunteers to events page" do
    volunteer = create_volunteer("viewer")
    create_event("main", required_volunteers: 4)

    login_volunteer(volunteer)
    get volunteer_dashboard_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Open events are available on the")
    expect(response.body).to include("Events page")
    expect(response.body).not_to include("Sign Up")
  end

  it "shows only the logged-in volunteer assigned events and history" do
    volunteer = create_volunteer("owner")
    other_volunteer = create_volunteer("other")
    active_event = create_event("active", event_status: :open, event_date: Date.new(2026, 3, 15))
    completed_event = create_event("completed", event_status: :open, event_date: Date.new(2026, 2, 20))
    hidden_event = create_event("hidden", event_status: :open, event_date: Date.new(2026, 3, 18))

    VolunteerAssignment.create!(volunteer:, event: active_event, assignment_status: :approved)
    completed_assignment = VolunteerAssignment.create!(
      volunteer:,
      event: completed_event,
      assignment_status: :approved
    )
    completed_event.update_column(:event_status, Event.event_statuses[:completed])
    completed_assignment.update!(
      assignment_status: :completed,
      hours_worked: 2.5,
      date_logged: completed_event.event_date
    )
    VolunteerAssignment.create!(volunteer: other_volunteer, event: hidden_event, assignment_status: :approved)

    login_volunteer(volunteer)
    get volunteer_dashboard_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("My Assigned Events")
    expect(response.body).to include("My Assignment History")
    doc = Nokogiri::HTML(response.body)
    assigned_table_text = doc.css("table")[0].text
    history_table_text = doc.css("table")[1].text

    expect(assigned_table_text).to include(active_event.title)
    expect(assigned_table_text).not_to include(hidden_event.title)
    expect(history_table_text).to include(completed_event.title)
    expect(history_table_text).to include("2.5")
    expect(history_table_text).not_to include(hidden_event.title)
  end
end
