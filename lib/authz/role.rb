# frozen_string_literal: true

module Authz
  class Role
    def self.get(name)
      @roles ||= {}
      @roles[name] ||= new(definitions[name])
    end

    def initialize(definition)
      @definition = definition
    end

    def permissions
      return @permissions if @permissions

      permission_list = []

      definition[:permissions].each do |resource, actions|
        actions.each do |action|
          permission_list << :"#{action}_#{resource}"
        end
      end

      included = definition[:include] || []

      included.each do |role|
        permission_list.concat(self.class.get(role.to_sym).permissions)
      end

      @permissions = permission_list.sort.uniq
    end

    private

    attr_reader :definition

    class << self
      def definitions
        @definitions ||= load_definitions
      end

      def load_definitions
        role_defs = {}

        Dir.glob(role_path).each do |file|
          definition = load_from_file(file)

          role_name = File.basename(file, '.*').to_sym
          role_defs[role_name] = merge_definitions(role_defs[role_name], definition)
        end

        role_defs
      end

      def load_from_file(path)
        definition = File.read(path)
        definition = YAML.safe_load(definition)
        definition.deep_symbolize_keys!
        definition[:include] ||= []
        definition[:permissions] ||= {}
        definition
      end

      def role_path
        Rails.root.join("config/authz/roles/*.yml")
      end

      def merge_definitions(existing, to_add)
        return to_add unless existing

        existing.merge(to_add) do |key, old_value, new_value|
          case key
          when :permissions
            old_value.merge(new_value) do |_key, old_permissions, new_permissions|
              (old_permissions + new_permissions).uniq
            end
          when :include
            (old_value + new_value).uniq
          else
            new_value || old_value
          end
        end
      end
    end
  end
end

Authz::Role.prepend_mod
