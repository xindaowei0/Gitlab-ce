# frozen_string_literal: true

module Ci
  module Runners
    module TokenPartition
      module_function

      def from(token)
        Authn::TokenField::Decoders::V1::RoutablePayload
          .new(token)
          .decode
          .try { |payload| ::Ci::Runner.runner_types.key(payload['t']) }
      end
    end
  end
end
