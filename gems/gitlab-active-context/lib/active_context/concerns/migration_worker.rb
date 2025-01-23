# frozen_string_literal: true

module ActiveContext
  module Concerns
    module MigrationWorker
      extend ActiveSupport::Concern

      MIGRATIONS_PATH = 'ee/db/active_context/migrate'

      def perform(*args)
      end
    end
  end
end
