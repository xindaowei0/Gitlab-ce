# frozen_string_literal: true

module Ci
  module PipelineCreation
    class ExitStatus
      def initialize
        @status = :draft
      end

      def draft?
        @status == :draft
      end

      def failed!
        @status = :failed
      end

      def failed?
        @status == :failed
      end

      def skipped!
        @status = :skipped
      end

      def skipped?
        @status == :skipped
      end
    end
  end
end
