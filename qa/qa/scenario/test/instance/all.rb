module QA
  module Scenario
    module Test
      ##
      # Base class for running the suite against any GitLab instance,
      # including staging and on-premises installation.
      #
      module Instance
        class All < Template
          include Bootable

          attribute :gitlab_address, '--address URL', 'Address of the instance to test'
          attribute :enable_feature, '--enable-feature FEATURE_FLAG', 'Enable a feature before running tests'
        end
      end
    end
  end
end
