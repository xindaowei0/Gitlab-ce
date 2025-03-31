# frozen_string_literal: true

module Search
  module AdvancedFinder
    module Backend
      class Legacy < Base
        def self.identifier
          :legacy
        end
      end
    end
  end
end
