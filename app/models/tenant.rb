# frozen_string_literal: true

# Tenant lives in global.sqlite3.
# role: "commission_agent" | "trader" | "cold_storage"
# slug: used as the SQLite filename for per-tenant DB (e.g. "btp_traders")
class Tenant < GlobalRecord
  has_secure_password

  ROLES = %w[commission_agent trader cold_storage].freeze

  validates :name,     presence: true
  validates :slug,     presence: true, uniqueness: true,
                       format: { with: /\A[a-z0-9_]+\z/,
                                 message: "only lowercase letters, numbers, underscores" }
  validates :role,     presence: true, inclusion: { in: ROLES }
  validates :email,    presence: true, uniqueness: true,
                       format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone,    presence: true

  # Human display helpers
  def commission_agent? = role == "commission_agent"
  def trader?           = role == "trader"
  def cold_storage?     = role == "cold_storage"

  def role_label
    role.humanize.titleize
  end
end
