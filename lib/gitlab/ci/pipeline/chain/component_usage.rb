# frozen_string_literal: true

module Gitlab
  module Ci
    module Pipeline
      module Chain
        class ComponentUsage < Chain::Base
          def perform!
            included_components.each do |component_hash|
              enqueue_tracking_job(component_hash)
            end
          end

          def break?
            false
          end

          private

          def enqueue_tracking_job(component_hash)
            serialized_hash = {
              'project_id' => component_hash[:project].id,
              'sha' => component_hash[:sha],
              'name' => component_hash[:name]
            }

            ::Ci::Catalog::Resources::TrackComponentUsageWorker.perform_async(
              serialized_hash,
              project.id,
              current_user&.id
            )
          end

          def included_components
            command.yaml_processor_result.included_components
          end
        end
      end
    end
  end
end
