# frozen_string_literal: true

module Gitlab
  module Ci
    module Components
      module Usages
        module Aggregators
          module Cursors
            class Base
              include Gitlab::Utils::StrongMemoize

              Window = Struct.new(:start_date, :end_date)

              CURSOR_REDIS_KEY_TTL = 7.days

              attr_reader :target_id, :window
              attr_accessor :last_used_by_project_id, :last_usage_count

              def initialize(redis_key, target_scope:)
                @redis_key = redis_key
                @target_scope = target_scope

                fetch_attributes!

                @initial_attributes = attributes.deep_dup
              end

              def target_id=(target_id)
                reset_last_usage_count if target_id != self.target_id
                @target_id = target_id
              end

              def advance
                if target_id < max_target_id
                  self.target_id += 1
                else
                  self.target_id = 0
                  self.window = next_window
                end
              end

              def data_ready?
                window.end_date < today
              end

              def changed?
                initial_attributes != attributes
              end

              def attributes
                {
                  target_id: target_id,
                  window: window,
                  last_used_by_project_id: last_used_by_project_id,
                  last_usage_count: last_usage_count
                }
              end

              def max_target_id
                target_scope.maximum(:id).to_i
              end
              strong_memoize_attr :max_target_id

              def save!
                Gitlab::Redis::SharedState.with do |redis|
                  redis.set(redis_key, attributes.to_json, ex: CURSOR_REDIS_KEY_TTL)
                end
              end

              private

              attr_reader :redis_key, :target_scope, :initial_attributes

              def window=(window)
                reset_last_usage_count if window != self.window
                @window = window
              end

              def reset_last_usage_count
                self.last_used_by_project_id = 0
                self.last_usage_count = 0
              end

              def fetch_attributes!
                data = Gitlab::Redis::SharedState.with do |redis|
                  raw = redis.get(redis_key)
                  raw.present? ? Gitlab::Json.parse(raw) : {}
                end.with_indifferent_access

                start_date = parse_date(data.dig(:window, :start_date))
                end_date = parse_date(data.dig(:window, :end_date))

                @target_id = data[:target_id] || default_target_id
                @window = start_date && end_date ? Window.new(start_date, end_date) : default_window
                @last_used_by_project_id = data[:last_used_by_project_id].to_i
                @last_usage_count = data[:last_usage_count].to_i

                self.window = default_window if use_default_window_when_lagging? && window.end_date < yesterday
              end

              # This time zone should be consistent with
              # `Ci::Catalog::Resources::Components::Usage#set_used_date`
              def today
                Date.today
              end
              strong_memoize_attr :today

              def yesterday
                Date.today - 1.day
              end
              strong_memoize_attr :yesterday

              def parse_date(date_str)
                Date.parse(date_str) if date_str
              end

              def default_target_id
                0
              end

              def use_default_window_when_lagging?
                false
              end

              def default_window
                raise NotImplementedError
              end

              def next_window
                raise NotImplementedError
              end
            end
          end
        end
      end
    end
  end
end
