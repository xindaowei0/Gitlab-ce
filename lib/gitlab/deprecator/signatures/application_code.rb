# frozen_string_literal: true

# rubocop:disable Gitlab/NamespacedClass -- This is not domain specific.
module Gitlab
  class Deprecator
    module Signatures
      class ApplicationCode < AbstractCode
        def signature
          return unless klass_name

          "#{klass_name}#{seperator}#{method_name}"
        end

        private

        def klass_name
          @klass_name ||= singleton? ? binding.receiver.name : binding.receiver.class.name
        end

        def method_name
          block? ? 'block' : binding.eval('__method__')
        end

        def seperator
          if block?
            '&'
          elsif singleton?
            '.'
          else
            '#'
          end
        end

        def singleton?
          binding.receiver.is_a?(Module)
        end

        def block?
          binding.frame_type == :block
        end
      end
    end
  end
end
# rubocop:enable Gitlab/NamespacedClass
