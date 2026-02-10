class Admin < ApplicationRecord
  has_secure_password

  #Validate Fields
  validates :username, presence: true, uniqueness: true
  validates :name, presence:true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  
end
