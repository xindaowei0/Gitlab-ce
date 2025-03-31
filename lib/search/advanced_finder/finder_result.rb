# frozen_string_literal: true

module Search
  module AdvancedFinder
    class FinderResult
      attr_reader :backend

      def initialize(backend:)
        @backend = backend
      end
    end
  end
end
