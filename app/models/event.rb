class Event < ApplicationRecord
  
  #Associations
  has_many :volunteer_assignments, dependent: :destroy
  has_many :volunteers, through: :volunteer_assignments

  #Enum
  enum :event_status, { open: 0, full: 1, completed: 2 }

  #Validate Fields
  validates :title, :description, :location, :event_date, :start_time, :end_time, presence: true
  validates :required_volunteers, numericality: { only_integer: true, greater_than: 0 }

end
