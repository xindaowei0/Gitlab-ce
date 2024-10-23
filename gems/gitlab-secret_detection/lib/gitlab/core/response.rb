# frozen_string_literal: true

module Gitlab
  module SecretDetection
    module Core
      # Response is the data object returned by the scan operation with the following structure
      #
      # +status+:: One of values from Gitlab::SecretDetection::Core::Status indicating the scan operation's status
      # +results+:: Array of Gitlab::SecretDetection::Core::Finding values. Default value is nil.
      # +metadata+:: Hash object containing additional meta information about the response. It is currently used
      #   to embed more information on error.
      class Response
        attr_reader :status, :results, :metadata

        def initialize(status, results = [], metadata = {})
          @status = status
          @results = results
          @metadata = metadata
        end

        def ==(other)
          self.class == other.class && other.state == state
        end

        def to_h
          {
            status:,
            metadata:,
            results: results&.map(&:to_h)
          }
        end

        protected

        def state
          [status, metadata, results]
        end
      end
    end
  end
end
