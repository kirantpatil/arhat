# frozen_string_literal: true

class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class
  # activerecord-tenanted: all subclasses use the per-tenant SQLite DB
  tenanted :primary
end
