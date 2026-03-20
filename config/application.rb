require_relative "boot"
require "rails/all"

Bundler.require(*Rails.groups)

module Arhat
  class Application < Rails::Application
    config.load_defaults 8.0

    # Autoload lib
    config.autoload_lib(ignore: %w[assets tasks])

    # Default locale
    config.i18n.default_locale = :en

    # Time zone for Karnataka / India
    config.time_zone = "Chennai"
    config.active_record.default_timezone = :local

    # Use global DB for session store (not tenanted)
    config.session_store :cookie_store, key: "_arhat_session"
  end
end
