# frozen_string_literal: true

# GlobalRecord lives in storage/global.sqlite3.
# It is NOT tenanted — shared across all tenants.
# Holds: Tenant (commission agents, traders, cold storages), Session.
class GlobalRecord < ActiveRecord::Base
  self.abstract_class = true
  connects_to database: { writing: :global, reading: :global }
end
