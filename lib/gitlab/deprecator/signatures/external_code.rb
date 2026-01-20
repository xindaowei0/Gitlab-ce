# frozen_string_literal: true

# rubocop:disable Gitlab/NamespacedClass -- This is not domain specific.
module Gitlab
  class Deprecator
    module Signatures
      class ExternalCode < AbstractCode
        def signature
          return rspec_signature if binding_from_spec_dir?
          return parent_module.name unless receiver_in_app_dir?

          receiver_with_inheritance
        end

        private

        def rspec_signature
          receiver.name
        end

        def parent_module
          receiver.module_parents[-2] || receiver
        end

        def receiver_with_inheritance
          "#{receiver.name}<#{method_owner.name}"
        end

        def receiver
          @receiver ||= binding.receiver.is_a?(Module) ? binding.receiver : binding.receiver.class
        end

        # This happens when the method is inherited from a dependency.
        def receiver_in_app_dir?
          receiver_location = Object.const_source_location(receiver.name).first

          SignatureBuilder.internal?(receiver_location)
        end

        def binding_from_spec_dir?
          source_location = binding.source_location.first

          SignatureBuilder.rspec?(source_location) && !SignatureBuilder.factory?(source_location)
        end

        def method_owner
          receiver.instance_method(method_name).owner
        end

        def method_name
          binding.eval('__method__')
        end
      end
    end
  end
end
# rubocop:enable Gitlab/NamespacedClass
