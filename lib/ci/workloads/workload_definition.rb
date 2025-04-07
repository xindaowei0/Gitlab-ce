# frozen_string_literal: true

module Ci
  module Workloads
    # For now this is a PORO but we anticipate as we add new functionality to workloads that this might require
    # persistence and this model would likely be an AR model.
    class WorkloadDefinition
      # @param job [Hash] a CI job hash
      # @return [Ci::Workloads::Workload] an workload
      def initialize(job)
        @job = job
      end

      def job
        @job
      end
    end
  end
end
