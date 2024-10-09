# frozen_string_literal: true

module API
  module Entities
    module Ci
      class Component < Grape::Entity
        expose(:content)
        expose(:path)
      end
    end
  end
end
