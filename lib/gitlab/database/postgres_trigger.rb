# frozen_string_literal: true

module Gitlab
  module Database
    # Backed by the postgres_triggers view
    class PostgresTrigger < SharedModel
      self.primary_key = :identifier

      scope :by_table_name, ->(table_name) { where(table_name: table_name) }
    end
  end
end
