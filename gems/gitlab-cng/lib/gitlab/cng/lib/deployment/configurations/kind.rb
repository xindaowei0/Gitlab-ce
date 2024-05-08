# frozen_string_literal: true

module Gitlab
  module Cng
    module Deployment
      module Configurations
        # Base class for creating new deployment configuration
        #
        class Kind < Base
          skip_pre_deployment_setup!
          skip_post_deployment_setup!
        end
      end
    end
  end
end
