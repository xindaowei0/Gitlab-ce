# frozen_string_literal: true

module QA
  module Scenario
    module Test
      module Omnibus
        class UpdateToNext < Test::Instance::All
          tags :health_check

          pipeline_mappings test_on_omnibus: ["update-from-patch-to-stable"]
        end
      end
    end
  end
end
