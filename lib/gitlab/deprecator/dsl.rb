# frozen_string_literal: true

# rubocop:disable Gitlab/NamespacedClass -- This is not domain specific.
module Gitlab
  class Deprecator
    module Dsl
      def gl_deprecate(*method_names, reference:)
        return if Rails.env.production?

        validate_reference!(reference)

        method_names.each do |method_name|
          deprecator = Gitlab::Deprecator.new(gl_deprecate_module_name, method_name, singleton_class?, reference)

          deprecate(method_name, deprecator: deprecator)
        end
      end

      def gl_deprecate_module_name
        singleton_class? ? attached_object.name : name
      end

      def validate_reference!(reference)
        uri = Addressable::URI.parse(reference)

        raise InvalidReferenceError, reference unless uri&.host == 'gitlab.com'
      end
    end
  end
end
# rubocop:enable Gitlab/NamespacedClass
