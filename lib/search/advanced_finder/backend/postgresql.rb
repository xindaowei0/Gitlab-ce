# frozen_string_literal: true

module Search
  module AdvancedFinder
    module Backend
      class Postgresql < Base
        def self.identifier
          :postgresql
        end
      end
    end
  end
end
