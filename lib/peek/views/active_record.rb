# frozen_string_literal: true

module Peek
  module Views
    class ActiveRecord < DetailedView
      def self.thresholds
        @thresholds ||= {
          production: {
            calls: 100,
            duration: 15,
            individual_call: 5
          },
          development: {
            calls: 100,
            duration: 3,
            individual_call: 1
          }
        }[Rails.env.to_sym]
      end

      private

      def setup_subscribers
        super

        subscribe('sql.active_record') do |_, start, finish, _, data|
          if Gitlab::SafeRequestStore.store[:peek_enabled]
            unless data[:cached]
              detail_store << {
                duration: finish - start,
                sql: data[:sql].strip,
                backtrace: Gitlab::Profiler.clean_backtrace(caller)
              }
            end
          end
        end
      end
    end
  end
end
