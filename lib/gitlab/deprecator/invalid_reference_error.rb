# frozen_string_literal: true

# rubocop:disable Gitlab/NamespacedClass -- This is not domain specific.
module Gitlab
  class Deprecator
    class InvalidReferenceError < RuntimeError
      def initialize(reference)
        super <<~ERR
          #{reference} is not a valid GitLab URI. Please use a valid one.
        ERR
      end
    end
  end
end
# rubocop:enable Gitlab/NamespacedClass
