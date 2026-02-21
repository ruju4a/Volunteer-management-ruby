# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Events index", type: :request do
  def create_admin(suffix)
    Admin.create!(
      username: "events_admin_#{suffix}",
      name: "Events Admin #{suffix}",
      email: "events_admin_#{suffix}@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  def create_volunteer(suffix)
    Volunteer.create!(
      username: "events_volunteer_#{suffix}",
      full_name: "Events Volunteer #{suffix}",
      email: "events_volunteer_#{suffix}@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  def create_event(suffix, attrs = {})
    Event.create!(
      {
        title: "Events Index #{suffix}",
        description: "Description #{suffix}",
        location: "Location #{suffix}",
        event_date: Date.new(2026, 3, 12),
        start_time: "09:00",
        end_time: "12:00",
        required_volunteers: 3,
        event_status: :open
      }.merge(attrs)
    )
  end

  def login_as_admin(admin)
    post login_path, params: {
      session: {
        role: "admin",
        username: admin.username,
        password: "password123"
      }
    }
  end

  def login_as_volunteer(volunteer)
    post login_path, params: {
      session: {
        role: "volunteer",
        username: volunteer.username,
        password: "password123"
      }
    }
  end

  it "shows required and current volunteers for admins" do
    admin = create_admin("viewer")
    volunteer = create_volunteer("assigned")
    event = create_event("main", required_volunteers: 3)
    VolunteerAssignment.create!(volunteer:, event:, assignment_status: :approved)

    login_as_admin(admin)
    get events_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Required Volunteers")
    expect(response.body).to include("Current Volunteers")
    expect(response.body).to include(">3<")
    expect(response.body).to include(">1<")
  end

  it "shows a sign up action for volunteers when not assigned" do
    volunteer = create_volunteer("signup")
    create_event("volunteer_signup")

    login_as_volunteer(volunteer)
    get events_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Sign Up")
  end

  it "shows requested status for volunteers when already assigned" do
    volunteer = create_volunteer("requested")
    event = create_event("requested")
    VolunteerAssignment.create!(volunteer:, event:, assignment_status: :pending)

    login_as_volunteer(volunteer)
    get events_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Requested (pending)")
    expect(response.body).not_to include("Sign Up")
  end
end
