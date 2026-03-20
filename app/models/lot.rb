# frozen_string_literal: true

# A Lot represents one consignment/arrival from a farmer.
# Status flow: arrived → weighed → graded → sold / stored
class Lot < ApplicationRecord
  belongs_to :farmer
  has_many   :lot_items, dependent: :destroy

  STATUSES = %w[arrived weighed graded sold stored].freeze

  validates :lot_number, presence: true, uniqueness: { scope: :farmer_id }
  validates :arrival_date, presence: true
  validates :status, inclusion: { in: STATUSES }

  before_validation :set_defaults, on: :create

  accepts_nested_attributes_for :lot_items,
    reject_if: :all_blank,
    allow_destroy: true

  def total_bags
    lot_items.sum(:bags)
  end

  def total_weight_kg
    lot_items.sum(:weight_kg)
  end

  def status_badge_class
    {
      "arrived" => "badge-arrived",
      "weighed" => "badge-weighed",
      "graded"  => "badge-graded",
      "sold"    => "badge-sold",
      "stored"  => "badge-stored",
    }[status] || "badge-default"
  end

  private

  def set_defaults
    self.arrival_date ||= Date.today
    self.status       ||= "arrived"
    self.lot_number   ||= "LOT-#{Time.now.to_i}"
  end
end
