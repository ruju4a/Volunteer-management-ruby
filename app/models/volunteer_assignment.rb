class VolunteerAssignment < ApplicationRecord
  belongs_to :volunteer
  belongs_to :event

  #Enum
  enum :assignment_status, {pending: 0, approved: 1, completed: 2, cancelled: 3 }

  #Validate Fields
  validates :assignment_status, presence: true
  validates :hours_worked, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  
end
