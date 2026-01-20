# frozen_string_literal: true

# rubocop:disable Gitlab/NamespacedClass -- This is not domain specific.
module Gitlab
  class Deprecator
    module Signatures
      class AbstractCode
        def initialize(binding)
          @binding = binding
        end

        def signature
          raise NotImplementedError
        end

        private

        attr_reader :binding
      end
    end
  end
end
# rubocop:enable Gitlab/NamespacedClass
