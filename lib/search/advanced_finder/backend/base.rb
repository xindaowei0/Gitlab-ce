# frozen_string_literal: true

module Search
  module AdvancedFinder
    module Backend
      class Base
        def self.identifier
          raise NotImplementedError
        end
      end
    end
  end
end
