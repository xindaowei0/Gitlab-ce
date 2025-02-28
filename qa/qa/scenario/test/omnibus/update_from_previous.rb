# frozen_string_literal: true

module QA
  module Scenario
    module Test
      module Omnibus
        class UpdateFromPrevious < Test::Instance::All
          tags :health_check

          pipeline_mappings test_on_omnibus: %w[update-minor update-major update-patch]
        end
      end
    end
  end
end
