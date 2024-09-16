# frozen_string_literal: true

module Resolvers
  module Ci
    class ProjectLatestPipelineDetailedStatusResolver < BaseResolver
      type Types::Ci::DetailedStatusType, null: true

      def resolve
        return unless object.pipeline_status.has_status?

        latest_pipelines = BatchLoader::GraphQL.for(object.pipeline_status.sha).batch do |shas, loader|
          preload_pipelines = ::Ci::Pipeline.latest_pipeline_per_commit(shas, nil, [:project])

          shas.each do |sha|
            pipeline = preload_pipelines[sha]
            pipeline&.number_of_warnings # preload number of warnings

            loader.call(sha, pipeline)
          end
        end

        ::Gitlab::Graphql::Lazy.with_value(latest_pipelines) do |latest_pipeline|
          next nil if latest_pipeline.nil? || !Ability.allowed?(current_user, :read_pipeline, latest_pipeline)

          latest_pipeline.detailed_status(current_user)
        end
      end
    end
  end
end
