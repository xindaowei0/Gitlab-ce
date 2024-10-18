# frozen_string_literal: true

# Base class for CI integrations
# List methods you need to implement to get your CI integration
# working with GitLab merge requests
module Integrations
  module Instance
    class BaseCi < Integration
      include Integrations::Base::BaseCi
    end
  end
end
