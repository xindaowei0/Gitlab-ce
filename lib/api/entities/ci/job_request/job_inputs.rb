# frozen_string_literal: true

module API
  module Entities
    module Ci
      module JobRequest
        class JobInputs < Grape::Entity
          expose :name
          expose :value
          expose :type
        end
      end
    end
  end
end
