# frozen_string_literal: true

module Gitlab
  module Patch
    module SidekiqSamplingPoller
      def enqueue
        super

        sample_and_record
      end

      def sample_and_record
        Gitlab::Database::LoadBalancing.base_models.each do |model|
          Gitlab::Database::StatActivitySampler.new(model.connection).execute
        end
      end
    end
  end
end
