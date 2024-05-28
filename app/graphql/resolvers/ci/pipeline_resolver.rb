# frozen_string_literal: true

module Resolvers
  module Ci
    class PipelineResolver < BaseResolver
      include LooksAhead

      type Types::Ci::PipelineType.connection_type, null: true
      extras [:lookahead]

      alias_method :pipeline, :object

      def resolve_with_lookahead
        apply_lookahead(pipeline)
      end
    end
  end
end
