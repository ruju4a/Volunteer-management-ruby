# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Role route access", type: :request do
  def create_admin(suffix)
    Admin.create!(
      username: "route_admin_#{suffix}",
      name: "Route Admin #{suffix}",
      email: "route_admin_#{suffix}@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  def create_volunteer(suffix)
    Volunteer.create!(
      username: "route_volunteer_#{suffix}",
      full_name: "Route Volunteer #{suffix}",
      email: "route_volunteer_#{suffix}@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  def create_event(suffix)
    Event.create!(
      title: "Route Event #{suffix}",
      description: "Description #{suffix}",
      location: "Location #{suffix}",
      event_date: Date.new(2026, 3, 15),
      start_time: "09:00",
      end_time: "12:00",
      required_volunteers: 2,
      event_status: :open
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

  it "blocks volunteers from admin-only dashboard urls" do
    volunteer = create_volunteer("blocked_from_admin")
    login_as_volunteer(volunteer)

    get admin_dashboard_path
    expect(response).to redirect_to(volunteer_dashboard_path)
    expect(flash[:alert]).to eq("Access denied.")

    get volunteers_path
    expect(response).to redirect_to(volunteer_dashboard_path)
    expect(flash[:alert]).to eq("Access denied.")
  end

  it "blocks admins from volunteer-only urls" do
    admin = create_admin("blocked_from_volunteer")
    login_as_admin(admin)

    get volunteer_dashboard_path
    expect(response).to redirect_to(admin_dashboard_path)
    expect(flash[:alert]).to eq("Access denied.")

    get login_path
    expect(response).to redirect_to(admin_dashboard_path)
    expect(flash[:alert]).to eq("Access denied.")
  end

  it "allows volunteers to access dashboard-linked areas" do
    volunteer = create_volunteer("allowed")
    event = create_event("allowed")
    assignment = VolunteerAssignment.create!(volunteer:, event:)
    login_as_volunteer(volunteer)

    get volunteer_dashboard_path
    expect(response).to have_http_status(:ok)

    get events_path
    expect(response).to have_http_status(:ok)

    get assignments_path
    expect(response).to have_http_status(:ok)

    get assignment_path(assignment)
    expect(response).to have_http_status(:ok)

    get volunteer_path(volunteer)
    expect(response).to have_http_status(:ok)
  end

  it "allows admins to access dashboard-linked areas" do
    admin = create_admin("allowed")
    event = create_event("admin_allowed")
    login_as_admin(admin)

    get admin_dashboard_path
    expect(response).to have_http_status(:ok)

    get events_path
    expect(response).to have_http_status(:ok)

    get volunteers_path
    expect(response).to have_http_status(:ok)

    get assignments_path
    expect(response).to have_http_status(:ok)

    get edit_admin_profile_path
    expect(response).to have_http_status(:ok)

    get event_path(event)
    expect(response).to have_http_status(:ok)
  end
end
