# frozen_string_literal: true

class AssignmentsController < ApplicationController
  before_action :set_assignment, only: %i[show edit update destroy]

  # GET /assignments
  def index
    @assignments = VolunteerAssignment.includes(:volunteer, :event).all
  end

  # GET /assignments/1
  def show
  end

  # GET /assignments/new
  def new
    @assignment = VolunteerAssignment.new
  end

  # GET /assignments/1/edit
  def edit
  end

  # POST /assignments
  def create
    @assignment = VolunteerAssignment.new(assignment_params)
    if @assignment.save
      redirect_to assignment_path(@assignment), notice: "Assignment was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /assignments/1
  def update
    if @assignment.update(assignment_params)
      redirect_to assignment_path(@assignment), notice: "Assignment was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /assignments/1
  def destroy
    @assignment.destroy
    redirect_to assignments_url, notice: "Assignment was successfully removed."
  end

  private

  def set_assignment
    @assignment = VolunteerAssignment.find(params[:id])
  end

  def assignment_params
    params.require(:volunteer_assignment).permit(:volunteer_id, :event_id, :assignment_status, :hours_worked, :date_logged)
  end
end
