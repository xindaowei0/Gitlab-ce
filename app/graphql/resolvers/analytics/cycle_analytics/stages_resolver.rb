# frozen_string_literal: true

module Resolvers
  module Analytics
    module CycleAnalytics
      class StagesResolver < BaseResolver
        type [Types::Analytics::CycleAnalytics::ValueStreams::StageType], null: true

        argument :id, ID, required: false, description: 'Value stream stage id.'

        def resolve(id: nil)
          stages = list_stages({ value_stream: object })

          stages = [stages.find { |stage| stage.name == id }].compact if id
          stages
        end

        private

        def list_stages(list_service_params)
          ::Analytics::CycleAnalytics::Stages::ListService.new(
            parent: namespace,
            current_user: current_user,
            params: list_service_params
          ).execute[:stages]
        end

        def namespace
          object.project.project_namespace
        end
      end
    end
  end
end

Resolvers::Analytics::CycleAnalytics::StagesResolver.prepend_mod
