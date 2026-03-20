# frozen_string_literal: true

class DashboardController < ApplicationController
  def index
    if commission_agent?
      load_commission_agent_stats
    elsif trader?
      load_trader_stats
    elsif cold_storage?
      load_cold_storage_stats
    end
  end

  private

  def load_commission_agent_stats
    @farmers_count    = Farmer.count
    @lots_today       = Lot.where(arrival_date: Date.today).count
    @lots_active      = Lot.where(status: %w[arrived weighed]).count
    @recent_lots      = Lot.includes(:farmer, :lot_items)
                           .order(created_at: :desc).limit(10)
    @bags_today       = LotItem.joins(:lot)
                               .where(lots: { arrival_date: Date.today })
                               .sum(:bags)
    @variety_summary  = LotItem.joins(:lot)
                               .where(lots: { arrival_date: Date.today })
                               .group(:variety)
                               .sum(:bags)
  end

  def load_trader_stats
    # Traders see summary across all lots available for purchase
    @lots_available   = Lot.where(status: "graded").includes(:farmer, :lot_items)
    @variety_summary  = LotItem.joins(:lot)
                               .where(lots: { status: "graded" })
                               .group(:variety).sum(:bags)
  end

  def load_cold_storage_stats
    @lots_stored      = Lot.where(status: "stored").includes(:farmer, :lot_items)
    @total_bags_stored = LotItem.joins(:lot)
                                .where(lots: { status: "stored" }).sum(:bags)
    @variety_summary   = LotItem.joins(:lot)
                                .where(lots: { status: "stored" })
                                .group(:variety).sum(:bags)
  end
end
