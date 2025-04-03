# frozen_string_literal: true

module QA
  module Scenario
    module Test
      module Instance
        class Cell < All
          # This is a placeholder for Cell Specific tests later
          # Or we can use tags :cell for Cell related specs
          spec_glob_pattern "qa/specs/features/**/3_create/**/*_spec.rb"
        end
      end
    end
  end
end
