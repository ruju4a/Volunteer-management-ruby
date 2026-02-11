class Volunteer < ApplicationRecord
  has_secure_password

  #Associations
  has_many :volunteer_assignments, dependent: :destroy
  has_many :events, through: :volunteer_assignments 

  #Validate Fields
  validates :username, presence: true, uniqueness: true
  validates :full_name, presence:true
  validates :email, presence:true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  #Calculated Field
  def total_hours
    volunteer_assignments.completed.sum(:hours_worked) || 0
  end
end
