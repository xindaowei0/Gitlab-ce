# frozen_string_literal: true

module Gitlab
  module Database
    module QueryAnalyzers
      class Capture < Base
        class << self
          def enabled?
            Gitlab::Runtime.application?
          end

          def analyze(parsed)
            return unless capturing?

            db_name = parsed.connection.pool.db_config.name.delete_suffix('_replica')
            capture_task = Gitlab::Database::Capture::Tasks[db_name]

            return unless capture_task

            statement = {
              raw: parsed.raw
            }

            capture_task.push(statement.as_json)
          end

          private

          def capturing?
            ::Feature.enabled?(:database_capture, ::Feature.current_pod, type: :ops)
          rescue PG::UndefinedTable
            false
          end
        end
      end
    end
  end
end
