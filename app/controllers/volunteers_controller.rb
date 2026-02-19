# frozen_string_literal: true

class VolunteersController < ApplicationController
  before_action :require_login, unless: :registration_action?
  before_action :require_admin, except: %i[new create], unless: :registration_action?
  before_action :require_admin, only: %i[new create], unless: :registration_action?
  before_action :set_volunteer, only: %i[show edit update destroy]

  # GET /volunteers
  def index
    @volunteers = Volunteer.all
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
    @volunteer.destroy
    redirect_to volunteers_url, notice: "Volunteer was successfully removed."
  end

  private

  def set_volunteer
    @volunteer = Volunteer.find(params[:id])
  end

  def volunteer_params
    params.require(:volunteer).permit(:full_name, :email, :username, :phone, :address, :skills, :password, :password_confirmation)
  end

  def registration_action?
    request.path == new_volunteer_registration_path || request.path == volunteer_registration_path
  end

end
