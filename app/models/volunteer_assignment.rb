class VolunteerAssignment < ApplicationRecord
  belongs_to :volunteer
  belongs_to :event

  after_commit :update_event_status, on: %i[create update destroy]

  #Enum
  enum :assignment_status, {pending: 0, approved: 1, completed: 2, cancelled: 3 }

  #Validate Fields
  validate :event_must_be_open
  validate :date_logged_matches_event_date
  validate :completed_only_after_event_completed
  validate :completed_requires_hours_and_date
  validate :hours_worked_within_event_duration
  validate :pending_not_allowed_on_existing_assignment
  validates :volunteer, :event, presence: true
  validates :assignment_status, presence: true
  validates :hours_worked, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :volunteer_id, uniqueness: {scope: :event_id}   #Stop duplicate registrations
  
  private
    def event_must_be_open
      return if event.nil?
      return unless new_record? || will_save_change_to_event_id?

      if event.completed?
        errors.add(:event, "Event is Completed!")
      elsif event.full? 
        errors.add(:event, "Event is Full")
      end
    end

    def date_logged_matches_event_date
      return if date_logged.blank? || event.blank?
      return if date_logged == event.event_date

      errors.add(:date_logged, "must match the event date (#{event.event_date}).")
    end

    def completed_only_after_event_completed
      return unless completed?
      return if event.blank? || event.completed?

      errors.add(:assignment_status, "can be marked completed only after the event is completed.")
    end

    def completed_requires_hours_and_date
      return unless completed?

      errors.add(:hours_worked, "must be entered when assignment is completed.") if hours_worked.blank?
      errors.add(:date_logged, "must be entered when assignment is completed.") if date_logged.blank?
    end

    def hours_worked_within_event_duration
      return if hours_worked.blank? || event.blank?
      return if event.start_time.blank? || event.end_time.blank?

      duration_hours = ((event.end_time - event.start_time) / 3600.0)
      return if duration_hours.negative?
      return if hours_worked <= duration_hours

      errors.add(:hours_worked, "cannot exceed event duration (#{duration_hours.round(2)} hours).")
    end

    def pending_not_allowed_on_existing_assignment
      return unless persisted?
      return unless will_save_change_to_assignment_status?
      return unless pending?

      errors.add(:assignment_status, "cannot be changed back to pending.")
    end
  
  def update_event_status
    return unless event && !event.destroyed?  # safe guard

    event.update_status_based_on_slots
  end
end
