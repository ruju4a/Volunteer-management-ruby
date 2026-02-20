# frozen_string_literal: true

class VolunteersController < ApplicationController
  before_action :require_login, unless: :registration_action?
  # before_action :require_admin, except: %i[new create], unless: :registration_action?
  # before_action :require_admin, only: %i[new create], unless: :registration_action?
  before_action :set_volunteer, only: %i[show edit update destroy]
  before_action :authorize_volunteer_access, only: %i[show edit update destroy]

  # GET /volunteers
  # def index
  #   if current_user.is_a?(Admin)
  #     @assignments = VolunteerAssignment.all.includes(:event, :volunteer)
  #   else
  #     @assignments = current_user.volunteer_assignments.includes(:event)
  #   end
  # end
  def index
    if current_user.is_a?(Admin)
      @volunteers = Volunteer.all.order(:full_name)
    else
      redirect_to volunteer_dashboard_path, alert: "Access denied."
    end
  end

  # GET /volunteers/1
  def show
  end

  # GET /volunteers/new
  def new
    @volunteer = Volunteer.new
  end

  # GET /volunteers/1/edit
  def edit
  end

  # POST /volunteers
  def create
    @volunteer = Volunteer.new(volunteer_params)
    if @volunteer.save
      if registration_action?
        redirect_to login_path,
                    notice: "Volunteer was successfully created.",
                    registration_notice: "Registration successful. Your volunteer account has been created."
      else
        redirect_to volunteer_path(@volunteer), notice: "Volunteer was successfully created."
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /volunteers/1
  def update
    if @volunteer.update(volunteer_params)
      redirect_to @volunteer, notice: "Volunteer was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /volunteers/1
  def destroy
    if current_user.is_a?(Admin) || current_user == @volunteer
      @volunteer.destroy

      if current_user.is_a?(Volunteer)
        reset_session
        redirect_to login_path, notice: "Your account has been deleted."
      else
        redirect_to volunteers_path, notice: "Volunteer removed."
      end
    else
      redirect_to volunteer_dashboard_path, alert: "Access denied."
    end
  end

  private

  def set_volunteer
    @volunteer = Volunteer.find(params[:id])
  end

  def volunteer_params
    if registration_action? || current_user.is_a?(Admin)
      params.require(:volunteer).permit(
        :full_name, :email, :username,
        :phone, :address, :skills,
        :password, :password_confirmation
      )
    else
      params.require(:volunteer).permit(
        :full_name,
        :password,
        :password_confirmation,
        :phone,
        :address,
        :skills
      )
    end
  end

  def registration_action?
    request.path == new_volunteer_registration_path || request.path == volunteer_registration_path
  end

  def authorize_volunteer_access
    return if current_user.is_a?(Admin)

    unless current_user == @volunteer
      redirect_to volunteer_dashboard_path, alert: "Access denied."
    end
  end

end
