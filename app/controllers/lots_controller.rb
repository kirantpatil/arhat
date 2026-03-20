# frozen_string_literal: true

class LotsController < ApplicationController
  before_action :require_trader_or_agent!
  before_action :set_farmer, only: %i[new create]
  before_action :set_lot,    only: %i[show edit update destroy]

  def index
    @status  = params[:status]
    @lots    = Lot.includes(:farmer, :lot_items).order(arrival_date: :desc)
    @lots    = @lots.where(status: @status) if @status.present?
  end

  def show
    @lot_items = @lot.lot_items
  end

  def new
    @lot = @farmer.lots.build
    @lot.lot_items.build
  end

  def create
    @lot = @farmer.lots.build(lot_params)
    if @lot.save
      redirect_to [@farmer, @lot], notice: "Lot #{@lot.lot_number} created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @farmer = @lot.farmer
    @lot.lot_items.build if @lot.lot_items.empty?
  end

  def update
    @farmer = @lot.farmer
    if @lot.update(lot_params)
      redirect_to lot_path(@lot), notice: "Lot updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    farmer = @lot.farmer
    @lot.destroy
    redirect_to farmer_path(farmer), notice: "Lot removed."
  end

  private

  def set_farmer
    @farmer = Farmer.find(params[:farmer_id])
  end

  def set_lot
    @lot = Lot.includes(:farmer, :lot_items).find(params[:id])
  end

  def lot_params
    params.require(:lot).permit(
      :lot_number, :arrival_date, :status,
      :vehicle_number, :driver_name, :source_market,
      :advance_paid, :notes,
      lot_items_attributes: [
        :id, :variety, :grade, :bags, :weight_kg, :rate_per_kg, :notes, :_destroy
      ]
    )
  end
end
