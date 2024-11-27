# frozen_string_literal: true

# Used to represent combined Security Reports. This is typically done for vulnerability deduplication purposes.

module Gitlab
  module Ci
    module Reports
      module Security
        class AggregatedFinding
          attr_reader :findings

          def initialize(pipeline, findings)
            @pipeline = pipeline
            @findings = findings
          end

          def created_at
            @pipeline.created_at
          end
        end
      end
    end
  end
end
