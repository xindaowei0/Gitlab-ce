# frozen_string_literal: true

module Authz
  module Concerns
    module YamlLoadable
      extend ActiveSupport::Concern

      class_methods do
        def all
          @all ||= load_all
        end

        def get(name)
          all[name.to_sym]
        end

        def defined?(name)
          all.key?(name.to_sym)
        end

        private

        def load_all
          items = {}

          Dir.glob(config_path).each do |file|
            item = load_from_file(file)
            items[item.name.to_sym] = item
          end

          items
        end

        def load_from_file(path)
          definition_data = File.read(path)
          definition = YAML.safe_load(definition_data)
          definition.deep_symbolize_keys!
          new(definition, path)
        end

        def config_path
          raise NotImplementedError, "#{self} must implement .config_path"
        end
      end
    end
  end
end
