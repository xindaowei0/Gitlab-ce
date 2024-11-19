# frozen_string_literal: true

module Gitlab
  module Database
    # Backed by the postgres_table_sizes view
    class PostgresTableSize < SharedModel
      SMALL = 10.gigabytes
      LARGE = 50.gigabytes
      OVER_LIMIT = 100.gigabytes

      self.primary_key = 'identifier'
      self.table_name = 'postgres_table_sizes'

      scope :small, -> { where('size_in_bytes > ?', SMALL) }
      scope :large, -> { where('size_in_bytes > ?', LARGE) }
      scope :over_limit, -> { where('size_in_bytes > ?', OVER_LIMIT) }
    end
  end
end
