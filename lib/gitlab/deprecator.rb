# frozen_string_literal: true

# rubocop:disable Gitlab/NamespacedClass -- This is not domain specific.
module Gitlab
  class Deprecator
    IGNORED_BINDINGS_DEPTH = 3

    def initialize(module_name, method_name, is_singleton, reference)
      @module_name = module_name
      @method_name = method_name.to_s
      @is_singleton = is_singleton
      @reference = reference
    end

    attr_reader :module_name, :method_name, :is_singleton, :reference

    def deprecation_warning(...)
      signature_builder = SignatureBuilder.new(callers)

      return if allowed_usages.include?(signature_builder.signature)

      raise DeprecatedMethodUseError.new(method_signature, signature_builder.signature, reference)
    end

    def callers
      binding.callers[IGNORED_BINDINGS_DEPTH..]
    end

    def method_signature
      @method_signature ||= "#{module_name}#{method_type_identifier}#{method_name}"
    end

    def method_type_identifier
      is_singleton ? '.' : '#'
    end

    def allowed_usages
      @allowed_usages ||= config.dig(module_name, config_namespace, method_name, 'allowed').to_a
    end

    def config_namespace
      is_singleton ? 'singleton' : 'instance'
    end

    def config
      YAML.load_file(config_file_path)
    end

    def config_file_path
      Rails.root.join('config/gl_deprecations.yml').to_s
    end
  end
end
# rubocop:enable Gitlab/NamespacedClass
