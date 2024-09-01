# frozen_string_literal: true

module Gitlab
  module Ci
    module Parsers
      module Sbom
        module Source
          class ComponentDependencyScanning < BaseSource
            REQUIRED_ATTRIBUTES = [
              %w[reachability]
            ].freeze

            private

            def type
              :component_dependency_scanning
            end
          end
        end
      end
    end
  end
end
