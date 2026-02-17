class VolunteerAssignment < ApplicationRecord
  belongs_to :volunteer
  belongs_to :event

  after_commit :update_event_status
  after_destroy :update_event_status

  #Enum
  enum :assignment_status, {pending: 0, approved: 1, completed: 2, cancelled: 3 }

  #Validate Fields
  validate :event_must_be_open
  validates :assignment_status, presence: true
  validates :hours_worked, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :volunteer_id, uniqueness: {scope: :event_id}   #Stop duplicate registrations
  
  private
    def event_must_be_open
      return if event.nil?

      if event.completed?
        errors.add(:event, "Event is Completed!")
      elsif event.full? 
        errors.add(:event, "Event is Full")
      end
    end
  
  def update_event_status
    event.update_status_based_on_slots
  end
end
