# frozen_string_literal: true

module API
  module Entities
    module Ci
      class RunnerControllerTokenWithToken < RunnerControllerToken
        expose :token, documentation: { type: 'string' }
      end
    end
  end
end
