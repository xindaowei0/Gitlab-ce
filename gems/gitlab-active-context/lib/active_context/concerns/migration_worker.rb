# frozen_string_literal: true

module ActiveContext
  module Concerns
    module MigrationWorker
      extend ActiveSupport::Concern

      def perform
        unless ActiveContext::Config.indexing_enabled?
          log "#{self.class} indexing disabled. Execution is skipped."
          return false
        end

        adapter = ActiveContext.adapter
        migrations = ActiveContext::Migration::Dictionary.migrations

        true
      end

      private

      def log(message)
        logger.info(structured_payload(message: message))
      end

      def logger
        ActiveContext::Config.logger
      end
    end
  end
end
