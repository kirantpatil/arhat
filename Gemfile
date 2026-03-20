source "https://rubygems.org"
ruby ">= 3.2"

gem "rails",               "~> 8.0"
gem "sqlite3",             "~> 2.1"
gem "puma",                ">= 5.0"
gem "activerecord-tenanted"           # per-tenant SQLite databases
gem "bcrypt",              "~> 3.1"   # has_secure_password
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "jbuilder"
gem "solid_cache"
gem "solid_queue"
gem "solid_cable"
gem "bootsnap", require: false
gem "kamal", require: false
gem "thruster", require: false

group :development, :test do
  gem "debug", platforms: %i[mri windows]
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
end

group :development do
  gem "web-console"
end
