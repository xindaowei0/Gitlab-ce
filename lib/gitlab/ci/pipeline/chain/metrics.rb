# frozen_string_literal: true

module Gitlab
  module Ci
    module Pipeline
      module Chain
        class Metrics < Chain::Base
          include Gitlab::InternalEventsTracking

          def perform!
            increment_pipeline_created_counter
            create_snowplow_event_for_pipeline_name
            track_inputs_usage
            track_input_types_usage
          end

          def break?
            false
          end

          def increment_pipeline_created_counter
            labels = {
              source: @pipeline.source,
              partition_id: @pipeline.partition_id
            }

            ::Gitlab::Ci::Pipeline::Metrics
              .pipelines_created_counter
              .increment(labels)
          end

          def create_snowplow_event_for_pipeline_name
            return unless @pipeline.pipeline_metadata&.name

            Gitlab::Tracking.event(
              self.class.name,
              'create_pipeline_with_name',
              project: @pipeline.project,
              user: @pipeline.user,
              namespace: @pipeline.project.namespace)
          end

          def track_inputs_usage
            return unless command.inputs.present?

            track_internal_event(
              'create_pipeline_with_inputs',
              project: @pipeline.project,
              user: @pipeline.user,
              additional_properties: {
                label: @pipeline.source,
                property: @pipeline.config_source,
                value: command.inputs.size
              }
            )
          end

          def track_input_types_usage
            return unless command.inputs.present?

            input_types = determine_input_types(command.inputs)

            input_types.each do |type, count|
              next if count == 0

              track_internal_event(
                'create_pipeline_input_with_input_type',
                project: @pipeline.project,
                user: @pipeline.user,
                additional_properties: {
                  label: @pipeline.source,
                  property: type,
                  value: count
                }
              )
            end
          end

          private

          def determine_input_types(inputs)
            type_counts = {
              'string' => 0,
              'array' => 0,
              'number' => 0,
              'boolean' => 0,
              'nil' => 0
            }

            inputs.each_value do |value|
              case value
              when Array
                type_counts['array'] += 1
              when Numeric
                type_counts['number'] += 1
              when TrueClass, FalseClass
                type_counts['boolean'] += 1
              when NilClass
                type_counts['nil'] += 1
              when String
                type_counts['string'] += 1
              end
            end

            type_counts
          end
        end
      end
    end
  end
end
