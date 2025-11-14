# frozen_string_literal: true

module Gitlab
  module Database
    module HealthStatus
      module Indicators
        class AutovacuumActiveOnTable
          def initialize(context)
            @tables = context.tables
          end

          def evaluate
            return Signals::NotAvailable.new(self.class, reason: 'indicator disabled') unless enabled?

            if active_autovacuums.empty?
              Signals::Normal.new(self.class, reason: 'no autovacuum running on any relevant tables')
            else
              Signals::Stop.new(self.class, reason: "autovacuum running on: #{active_autovacuums.join(', ')}")
            end
          end

          private

          attr_reader :tables

          def enabled?
            Feature.enabled?(:batched_migrations_health_status_autovacuum, type: :ops)
          end

          def active_autovacuums
            @active_autovacuums ||= Gitlab::Database::PostgresAutovacuumActivity.for_tables(tables)
          end
        end
      end
    end
  end
end
