# frozen_string_literal: true

module Resolvers
  module Analytics
    module CycleAnalytics
      class ValueStreamsResolver < BaseResolver
        type Types::Analytics::CycleAnalytics::ValueStreamType.connection_type, null: true

        argument :id, ID, required: false, description: 'Value stream id.'

        def resolve(id: nil)
          # FOSS only have default value stream available
          [
            default_value_stream(id: id)
          ].compact
        end

        private

        def default_value_stream(id: nil)
          value_stream = ::Analytics::CycleAnalytics::ValueStream.build_default_value_stream(object.project_namespace)
          return if id.present? && value_stream.name != id

          value_stream
        end
      end
    end
  end
end

Resolvers::Analytics::CycleAnalytics::ValueStreamsResolver.prepend_mod
