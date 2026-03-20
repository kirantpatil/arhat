# frozen_string_literal: true

class ApplicationController < ActionController::Base
  before_action :require_login

  helper_method :current_tenant, :logged_in?,
                :commission_agent?, :trader?, :cold_storage?

  private

  # ── Auth ─────────────────────────────────────────────────────────────────

  def require_login
    redirect_to login_path, alert: "Please log in." unless logged_in?
  end

  def logged_in?
    current_tenant.present?
  end

  def current_tenant
    @current_tenant ||= begin
      return nil unless session[:tenant_id]
      Tenant.find_by(id: session[:tenant_id], active: true)
    end
  end

  # ── Role guards ──────────────────────────────────────────────────────────

  def commission_agent?
    current_tenant&.commission_agent?
  end

  def trader?
    current_tenant&.trader?
  end

  def cold_storage?
    current_tenant&.cold_storage?
  end

  def require_commission_agent!
    unless commission_agent?
      redirect_to dashboard_path, alert: "Access restricted to Commission Agents."
    end
  end

  def require_trader_or_agent!
    unless commission_agent? || trader?
      redirect_to dashboard_path, alert: "Access restricted."
    end
  end

  # ── Storage helper ───────────────────────────────────────────────────────

  def ensure_tenant_db!
    # activerecord-tenanted creates the DB on first connection.
    # Ensure migrations are up when tenant logs in for first time.
    return unless current_tenant
    db_path = Rails.root.join("storage/tenants/#{current_tenant.slug}.sqlite3")
    return if File.exist?(db_path)

    ActiveRecord::Tenanted.with_tenant(current_tenant.slug) do
      ActiveRecord::MigrationContext.new(
        Rails.root.join("db/migrate"),
        ActiveRecord::SchemaMigration
      ).migrate
    end
  end
end
