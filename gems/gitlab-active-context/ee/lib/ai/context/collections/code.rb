# frozen_string_literal: true

module Ai
  module Context
    module Collections
      class Code
        include ::ActiveContext::Concerns::Collection

        MODELS = { 1 => { field: :embeddings_v1, model: 'text-embedding-005' } }.freeze

        def self.collection_name
          'gitlab_active_context_code'
        end

        def self.queue
          Queues::Code
        end

        def self.reference_klass
          References::Code
        end

        def self.routing(object)
          object[:routing]
        end

        def self.track_refs!(routing:, hashes:)
          hashes.each { |hash| track!({ id: hash, routing: routing }) }
        end

        def self.redact_unauthorized_results!(result)
          return result if result.user.nil?

          result.group_by { |r| r['project_id'] }.each_with_object([]) do |(project_id, project_objects), permitted|
            project = Project.id_in(project_id)&.first

            permitted.concat(project_objects) if project && Ability.allowed?(result.user, :read_code, project)
          end
        end
      end
    end
  end
end
