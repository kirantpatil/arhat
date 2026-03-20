# frozen_string_literal: true

class SessionsController < ApplicationController
  skip_before_action :require_login, only: %i[new create]
  layout "auth"

  def new
    redirect_to dashboard_path if logged_in?
  end

  def create
    tenant = Tenant.find_by(email: params[:email]&.downcase&.strip)

    if tenant&.authenticate(params[:password]) && tenant.active?
      session[:tenant_id]   = tenant.id
      session[:tenant_slug] = tenant.slug

      # Ensure per-tenant DB + migrations exist
      ensure_tenant_db_for(tenant)

      redirect_to dashboard_path, notice: "Welcome, #{tenant.name}!"
    else
      flash.now[:alert] = "Invalid email or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session.delete(:tenant_id)
    session.delete(:tenant_slug)
    redirect_to login_path, notice: "Logged out successfully."
  end

  private

  def ensure_tenant_db_for(tenant)
    dir = Rails.root.join("storage/tenants")
    FileUtils.mkdir_p(dir)

    db_path = dir.join("#{tenant.slug}.sqlite3")
    return if File.exist?(db_path)

    ActiveRecord::Tenanted.with_tenant(tenant.slug) do
      ctx = ActiveRecord::MigrationContext.new(
        Rails.root.join("db/migrate").to_s,
        ActiveRecord::Base.connection.schema_migration
      )
      ctx.migrate
    end
  rescue => e
    Rails.logger.error "Tenant DB init failed for #{tenant.slug}: #{e.message}"
  end
end
