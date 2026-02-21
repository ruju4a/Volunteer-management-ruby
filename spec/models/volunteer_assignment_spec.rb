# frozen_string_literal: true

require "rails_helper"

RSpec.describe VolunteerAssignment, type: :model do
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

  it "is valid with a volunteer, event, and default pending status" do
    volunteer = create_volunteer("base")
    event = create_event("base")

    assignment = described_class.new(volunteer:, event:)

    expect(assignment).to be_valid
    expect(assignment.assignment_status).to eq("pending")
  end

  it "enforces unique volunteer per event" do
    volunteer = create_volunteer("dup")
    event = create_event("dup")
    described_class.create!(volunteer:, event:)

    duplicate = described_class.new(volunteer:, event:)

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:volunteer_id]).to include("has already been taken")
  end

  it "requires volunteer and event to be present" do
    assignment = described_class.new

    expect(assignment).not_to be_valid
    expect(assignment.errors[:volunteer]).to include("can't be blank")
    expect(assignment.errors[:event]).to include("can't be blank")
  end

  it "rejects assignment for completed events when creating" do
    volunteer = create_volunteer("completed")
    event = create_event("completed", event_status: :completed)

    assignment = described_class.new(volunteer:, event:)

    expect(assignment).not_to be_valid
    expect(assignment.errors[:event]).to include("Event is Completed!")
  end

  it "rejects assignment for full events when creating" do
    volunteer = create_volunteer("full")
    event = create_event("full", required_volunteers: 1, event_status: :open)
    filler = create_volunteer("full_filler")
    described_class.create!(volunteer: filler, event:, assignment_status: :approved)
    expect(event.reload).to be_full

    assignment = described_class.new(volunteer:, event:)

    expect(assignment).not_to be_valid
    expect(assignment.errors[:event]).to include("Event is Full")
  end

  it "requires date_logged to match event date when provided" do
    volunteer = create_volunteer("date")
    event = create_event("date", event_date: Date.new(2026, 3, 3))

    assignment = described_class.new(
      volunteer:,
      event:,
      date_logged: Date.new(2026, 3, 4)
    )

    expect(assignment).not_to be_valid
    expect(assignment.errors[:date_logged]).to include("must match the event date (2026-03-03).")
  end

  it "allows completed status only after event completion" do
    volunteer = create_volunteer("status")
    event = create_event("status", event_status: :open)

    assignment = described_class.new(
      volunteer:,
      event:,
      assignment_status: :completed
    )

    expect(assignment).not_to be_valid
    expect(assignment.errors[:assignment_status]).to include("can be marked completed only after the event is completed.")
  end

  it "requires hours_worked and date_logged when assignment is completed" do
    volunteer = create_volunteer("completed_required_fields")
    event = create_event("completed_required_fields", event_status: :open)
    assignment = described_class.create!(
      volunteer:,
      event:,
      assignment_status: :approved
    )
    event.update_column(:event_status, Event.event_statuses[:completed])

    expect(assignment.update(assignment_status: :completed)).to be(false)
    expect(assignment.errors[:hours_worked]).to include("must be entered when assignment is completed.")
    expect(assignment.errors[:date_logged]).to include("must be entered when assignment is completed.")
  end

  it "rejects hours_worked above event duration" do
    volunteer = create_volunteer("hours")
    event = create_event("hours", start_time: "10:00", end_time: "12:00")

    assignment = described_class.new(
      volunteer:,
      event:,
      hours_worked: 2.5
    )

    expect(assignment).not_to be_valid
    expect(assignment.errors[:hours_worked]).to include("cannot exceed event duration (2.0 hours).")
  end

  it "does not allow persisted assignments to move back to pending" do
    volunteer = create_volunteer("pending")
    event = create_event("pending")
    assignment = described_class.create!(
      volunteer:,
      event:,
      assignment_status: :approved
    )

    expect(assignment.update(assignment_status: :pending)).to be(false)
    expect(assignment.errors[:assignment_status]).to include("cannot be changed back to pending.")
  end

  it "updates event status when approved assignment is created and removed" do
    event = create_event("callback", required_volunteers: 1, event_status: :open)
    volunteer = create_volunteer("callback")

    assignment = described_class.create!(
      volunteer:,
      event:,
      assignment_status: :approved
    )
    expect(event.reload.event_status).to eq("full")

    assignment.update!(assignment_status: :cancelled)
    expect(event.reload.event_status).to eq("open")

    assignment.destroy!
    expect(event.reload.event_status).to eq("open")
  end
end
