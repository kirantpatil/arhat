# frozen_string_literal: true

# Farmer belongs to a commission agent's tenant DB.
# Each commission agent sees only their own farmers.
class Farmer < ApplicationRecord
  has_many :lots, dependent: :destroy

  validates :name,    presence: true
  validates :phone,   presence: true
  validates :village, presence: true

  # Full address helper
  def full_address
    [address, village, taluk, district].compact.reject(&:blank?).join(", ")
  end

  # Total bags across all lots
  def total_bags
    lots.joins(:lot_items).sum("lot_items.bags")
  end

  # Active (arrived, not dispatched) lots
  def active_lots
    lots.where(status: %w[arrived weighed])
  end
end
