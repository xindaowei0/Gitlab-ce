# frozen_string_literal: true

module Resolvers
  module Analytics
    module CycleAnalytics
      module ValueStreams
        class StageMetricsGroupResolver < BaseResolver
          type ::Types::Analytics::CycleAnalytics::ValueStreams::StageMetricsType, null: true

          include ::Analytics::CycleAnalytics::StageMetricsArguments

          argument :project_ids, [GraphQL::Types::ID],
            required: false,
            description: 'ID of projects that contain the issue or the merge request.'
        end
      end
    end
  end
end

Resolvers::Analytics::CycleAnalytics::ValueStreams::StageMetricsResolver.prepend_mod
