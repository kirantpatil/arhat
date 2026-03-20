# config/initializers/tenant_resolver.rb
require_relative "../../lib/tenant_resolver"

Rails.application.config.middleware.use TenantResolver
