class VolunteersController < ApplicationController
  def new
    @volunteer = Volunteer.new
  end

  def create
    @volunteer = Volunteer.new(volunteer_params)

    if @volunteer.save
      redirect_to login_path, notice: "Volunteer account created. Please log in."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def volunteer_params
    params.require(:volunteer).permit(
      :username,
      :full_name,
      :email,
      :password,
      :password_confirmation,
      :phone,
      :address,
      :skills
    )
  end
end
