class Event < ApplicationRecord
  after_commit :update_status_based_on_slots, on: %i[create update], if: :saved_change_to_required_volunteers?

  #Associations
  has_many :volunteer_assignments, dependent: :destroy
  has_many :volunteers, through: :volunteer_assignments

  #Enum
  enum :event_status, { open: 0, full: 1, completed: 2 }

  #Validate Fields
  validates :title, :description, :location, :event_date, :start_time, :end_time, presence: true
  validates :required_volunteers, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validate :start_time_before_end_time

  def approved_assignments_count
    volunteer_assignments.approved.count
  end

  def update_status_based_on_slots
    return if completed?  #saftey check on completed event overide

    if approved_assignments_count >= required_volunteers
      update_column(:event_status, self.class.event_statuses[:full])
    else 
      update_column(:event_status, self.class.event_statuses[:open])
    end
  end


  private

  def start_time_before_end_time
    return if start_time.blank? || end_time.blank?
    return if start_time < end_time

    errors.add(:start_time, "must be before end time.")
  end
end
