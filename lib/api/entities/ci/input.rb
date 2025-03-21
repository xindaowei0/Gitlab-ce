# frozen_string_literal: true

module API
  module Entities
    module Ci
      class Input < Grape::Entity
        expose :id
        expose :name
        expose :value
      end
    end
  end
end
