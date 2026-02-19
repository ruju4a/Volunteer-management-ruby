class Admin < ApplicationRecord
  has_secure_password
  before_destroy :prevent_delete

  #Validate Fields
  validates :username, presence: true, uniqueness: true
  validates :name, presence:true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  private

  def prevent_delete
    errors.add(:base, "Admin accounts cannot be deleted.")
    throw :abort
  end
end
