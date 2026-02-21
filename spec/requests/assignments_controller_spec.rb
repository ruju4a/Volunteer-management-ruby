# frozen_string_literal: true

require "rails_helper"

RSpec.describe "AssignmentsController", type: :request do
  def create_admin(suffix)
    Admin.create!(
      username: "admin_#{suffix}",
      name: "Admin #{suffix}",
      email: "admin_#{suffix}@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  def create_volunteer(suffix)
    Volunteer.create!(
      username: "volunteer_#{suffix}",
      full_name: "Volunteer #{suffix}",
      email: "volunteer_#{suffix}@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  def create_event(suffix, attrs = {})
    defaults = {
      title: "Event #{suffix}",
      description: "Description #{suffix}",
      location: "Location #{suffix}",
      event_date: Date.new(2026, 3, 1),
      start_time: "09:00",
      end_time: "12:00",
      required_volunteers: 2,
      event_status: :open
    }
    Event.create!(defaults.merge(attrs))
  end

  def login_as(user, role:)
    post login_path, params: {
      session: {
        role:,
        username: user.username,
        password: "password123"
      }
    }
  end

  describe "authentication" do
    it "redirects to login when not authenticated" do
      get assignments_path

      expect(response).to redirect_to(login_path)
      expect(flash[:alert]).to eq("Please log in first.")
    end
  end

  describe "volunteer access" do
    it "shows only the logged-in volunteer assignments on index" do
      volunteer = create_volunteer("index_owner")
      other_volunteer = create_volunteer("index_other")
      event_a = create_event("index_a")
      event_b = create_event("index_b")
      own_assignment = VolunteerAssignment.create!(volunteer:, event: event_a)
      VolunteerAssignment.create!(volunteer: other_volunteer, event: event_b)

      login_as(volunteer, role: "volunteer")
      get assignments_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(own_assignment.event.title)
      expect(response.body).not_to include(event_b.title)
    end

    it "forces volunteer-controlled params on create" do
      volunteer = create_volunteer("create_owner")
      other_volunteer = create_volunteer("create_other")
      event = create_event("create")

      login_as(volunteer, role: "volunteer")
      expect do
        post assignments_path, params: {
          volunteer_assignment: {
            volunteer_id: other_volunteer.id,
            event_id: event.id,
            assignment_status: "approved",
            hours_worked: 7.0,
            date_logged: event.event_date
          }
        }
      end.to change(VolunteerAssignment, :count).by(1)

      assignment = VolunteerAssignment.order(:id).last
      expect(assignment.volunteer_id).to eq(volunteer.id)
      expect(assignment.assignment_status).to eq("pending")
      expect(assignment.hours_worked).to be_nil
      expect(assignment.date_logged).to be_nil
    end

    it "blocks volunteers from viewing another volunteer assignment" do
      volunteer = create_volunteer("show_owner")
      other_volunteer = create_volunteer("show_other")
      event = create_event("show")
      other_assignment = VolunteerAssignment.create!(volunteer: other_volunteer, event:)

      login_as(volunteer, role: "volunteer")
      get assignment_path(other_assignment)

      expect(response).to redirect_to(assignments_path)
      expect(flash[:alert]).to eq("Access denied.")
    end

    it "withdraws pending or approved assignments" do
      volunteer = create_volunteer("withdraw")
      event = create_event("withdraw")
      assignment = VolunteerAssignment.create!(volunteer:, event:, assignment_status: :approved)

      login_as(volunteer, role: "volunteer")
      patch withdraw_assignment_path(assignment)

      expect(response).to redirect_to(assignments_path)
      expect(flash[:notice]).to eq("Successfully withdrawn from event.")
      expect(assignment.reload.assignment_status).to eq("cancelled")
    end

    it "prevents withdraw from completed events" do
      volunteer = create_volunteer("withdraw_completed")
      event = create_event("withdraw_completed", event_status: :open)
      assignment = VolunteerAssignment.create!(volunteer:, event:, assignment_status: :approved)
      event.update_column(:event_status, Event.event_statuses[:completed])

      login_as(volunteer, role: "volunteer")
      patch withdraw_assignment_path(assignment)

      expect(response).to redirect_to(assignments_path)
      expect(flash[:alert]).to eq("Cannot withdraw from a completed event.")
    end
  end

  describe "admin access" do
    it "loads admin assignment index" do
      admin = create_admin("index")
      open_event = create_event("open", event_status: :open)
      create_event("full", event_status: :full)
      create_event("completed", event_status: :completed)
      volunteer = create_volunteer("index_admin")
      VolunteerAssignment.create!(volunteer:, event: open_event, assignment_status: :pending)

      login_as(admin, role: "admin")
      get assignments_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Events By Status")
      expect(response.body).to include("Assignments By Status")
      expect(response.body).to include("Pending Assignments")
      expect(response.body).to include(open_event.title)
    end

    it "redirects update back to event requests when from=event_requests" do
      admin = create_admin("event_requests")
      volunteer = create_volunteer("event_requests")
      event = create_event("event_requests")
      assignment = VolunteerAssignment.create!(volunteer:, event:, assignment_status: :pending)

      login_as(admin, role: "admin")
      patch assignment_path(assignment), params: {
        from: "event_requests",
        volunteer_assignment: {
          volunteer_id: volunteer.id,
          event_id: event.id,
          assignment_status: "approved"
        }
      }

      expect(response).to redirect_to(assignment_requests_event_path(event))
      expect(assignment.reload.assignment_status).to eq("approved")
    end

    it "prevents admin from marking completed when event is not completed" do
      admin = create_admin("completed_guard")
      volunteer = create_volunteer("completed_guard")
      event = create_event("completed_guard", event_status: :open)
      assignment = VolunteerAssignment.create!(volunteer:, event:, assignment_status: :approved)

      login_as(admin, role: "admin")
      patch assignment_path(assignment), params: {
        volunteer_assignment: {
          volunteer_id: volunteer.id,
          event_id: event.id,
          assignment_status: "completed"
        }
      }

      expect(response).to redirect_to(assignment_path(assignment))
      expect(assignment.reload.assignment_status).to eq("approved")
    end

    it "allows admins to view event requests while volunteers are denied" do
      admin = create_admin("requests_access")
      volunteer = create_volunteer("requests_access")
      event = create_event("requests_access")
      VolunteerAssignment.create!(volunteer:, event:, assignment_status: :pending)

      login_as(admin, role: "admin")
      get assignment_requests_event_path(event)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Assignments for #{event.title}")

      delete logout_path
      login_as(volunteer, role: "volunteer")
      get assignment_requests_event_path(event)
      expect(response).to redirect_to(volunteer_dashboard_path)
      expect(flash[:alert]).to eq("Access denied.")
    end
  end
end
