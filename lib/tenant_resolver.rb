# frozen_string_literal: true

# lib/tenant_resolver.rb
#
# activerecord-tenanted needs a "current tenant" set per request.
# We store the tenant slug in the Rails session after login.
# The resolver reads it and calls ActiveRecord::Tenanted.current_tenant=
#
# Resolution order:
#   1. session[:tenant_slug]   (post-login normal flow)
#   2. HTTP_HOST subdomain     (e.g. btp.arhat.local → "btp")
#   3. nil  →  anonymous / public routes (login page)

class TenantResolver
  def initialize(app)
    @app = app
  end

  def call(env)
    req    = ActionDispatch::Request.new(env)
    slug   = resolve_slug(req)

    if slug.present?
      ActiveRecord::Tenanted.with_tenant(slug) { @app.call(env) }
    else
      @app.call(env)
    end
  end

  private

  def resolve_slug(req)
    # 1. From signed cookie-based session
    session = req.session
    return session[:tenant_slug] if session[:tenant_slug].present?

    # 2. Subdomain fallback
    host = req.host.to_s
    sub  = host.split(".").first
    sub if sub.present? && sub != "www" && sub != "arhat"
  end
end
