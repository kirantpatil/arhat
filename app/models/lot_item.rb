# frozen_string_literal: true

# One line of a lot: variety × grade × bags × weight
class LotItem < ApplicationRecord
  belongs_to :lot

  # Byadgi chilli varieties
  VARIETIES = %w[KDL DABBI TEJA 5531 LAALI DB RUDRA 2043 OTHER].freeze

  # Standard grades
  GRADES = %w[FAQ A B C REJECT].freeze

  validates :variety,   presence: true, inclusion: { in: VARIETIES }
  validates :grade,     presence: true, inclusion: { in: GRADES }
  validates :bags,      presence: true, numericality: { greater_than: 0, only_integer: true }
  validates :weight_kg, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  def description
    "#{variety} / #{grade} — #{bags} bags"
  end
end
