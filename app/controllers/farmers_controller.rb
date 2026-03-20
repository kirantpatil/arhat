# frozen_string_literal: true

class FarmersController < ApplicationController
  before_action :require_commission_agent!
  before_action :set_farmer, only: %i[show edit update destroy]

  def index
    @q       = params[:q]
    @farmers = Farmer.order(:name)
    @farmers = @farmers.where("name LIKE ? OR village LIKE ? OR phone LIKE ?",
                              "%#{@q}%", "%#{@q}%", "%#{@q}%") if @q.present?
    @farmers_count = @farmers.count
  end

  def show
    @lots = @farmer.lots.includes(:lot_items).order(arrival_date: :desc)
  end

  def new
    @farmer = Farmer.new
  end

  def create
    @farmer = Farmer.new(farmer_params)
    if @farmer.save
      redirect_to @farmer, notice: "Farmer #{@farmer.name} added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @farmer.update(farmer_params)
      redirect_to @farmer, notice: "Farmer updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @farmer.destroy
    redirect_to farmers_path, notice: "Farmer removed."
  end

  private

  def set_farmer
    @farmer = Farmer.find(params[:id])
  end

  def farmer_params
    params.require(:farmer).permit(
      :name, :phone, :aadhaar_last4,
      :address, :village, :taluk, :district,
      :bank_account, :ifsc, :notes, :active
    )
  end
end
