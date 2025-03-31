# frozen_string_literal: true

module Search
  module AdvancedFinder
    module Finder
      extend ActiveSupport::Concern

      included do
        attr_reader :current_user, :params, :backend
      end

      # Initialize the finder with a current user and parameters
      # @param current_user [User] the current user
      # @param params [Hash] finder parameters including search, filtering, and pagination
      def initialize(current_user, params = {}, backend: nil)
        @current_user = current_user
        @params = params.with_indifferent_access
        @backend = backend || available_backends.first || raise(ArgumentError, 'No backend available')
      end

      def result
        raise NotImplementedError
      end

      # Check if a specific backend is available for this finder
      # @param backend_class [Class] the backend class to check
      # @return [Boolean] true if the backend is available
      def backend_available?(backend_class)
        available_backends.include?(backend_class)
      end

      # Execute the finder query and return the results using legacy finder
      def execute
        unless backend_available?(Search::AdvancedFinder::Backend::Legacy)
          raise ArgumentError, 'Legacy backend is not available'
        end

        legacy_finder.new(current_user, params).execute
      end

      private

      def available_backends
        [Search::AdvancedFinder::Backend::Legacy]
      end

      def legacy_finder
        raise NotImplementedError
      end
    end
  end
end
