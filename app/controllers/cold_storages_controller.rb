# frozen_string_literal: true

class ColdStoragesController < ApplicationController
  def index
    @lots_stored = Lot.where(status: "stored")
                      .includes(:farmer, :lot_items)
                      .order(updated_at: :desc)
    @variety_summary = LotItem.joins(:lot)
                               .where(lots: { status: "stored" })
                               .group(:variety).sum(:bags)
  end

  def show
    @lot = Lot.includes(:farmer, :lot_items).find(params[:id])
    unless @lot.status == "stored"
      redirect_to cold_storages_path, alert: "Lot is not in cold storage."
    end
  end
end
