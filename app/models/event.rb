class Event < ApplicationRecord
  
  #Associations
  has_many :volunteer_assignments, dependent: :destroy
  has_many :volunteers, through: :volunteer_assignments

  #Enum
  enum :event_status, { open: 0, full: 1, completed: 2 }

  #Validate Fields
  validates :title, :description, :location, :event_date, :start_time, :end_time, presence: true
  validates :required_volunteers, numericality: { only_integer: true, greater_than: 0 }

  def approved_assignments_count
    volunteer_assignments.approved.count
  end

  def update_status_based_on_slots
    return if completed?  #saftey check on completed event overide

    if approved_assignments_count >= required_volunteers
      update_column(:event_status, :full)
    else 
      update_column(:event_status, :open)
    end
  end


end
