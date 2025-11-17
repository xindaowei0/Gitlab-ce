# frozen_string_literal: true

module Authz
  class Permission
    include Authz::Concerns::YamlLoadable

    class << self
      def all_for_tokens
        permissions_in_groups = permission_groups_for_tokens.flat_map(&:permissions)
        permissions_for_tokens_not_in_groups = permissions_for_tokens.reject do |p|
          permissions_in_groups.include?(p.name.to_sym)
        end
        permission_groups_for_tokens + permissions_for_tokens_not_in_groups
      end

      def expand(name)
        PermissionGroup.defined?(name) ? PermissionGroup.get(name).permissions : [name]
      end

      private

      def permissions_for_tokens
        all.values.select(&:available_for_tokens?)
      end

      def permission_groups_for_tokens
        Authz::PermissionGroup.all.values.select(&:available_for_tokens?)
      end

      def config_path
        Rails.root.join("config/authz/permissions/**/*.yml")
      end
    end

    attr_reader :definition, :source_file

    def initialize(definition, source_file)
      @definition = definition
      @source_file = source_file
    end

    def name
      definition[:name]
    end

    def description
      definition[:description]
    end

    def action
      return definition[:action] if definition[:action]
      return name.delete_suffix("_#{resource}") if definition[:resource]

      name.split('_')[0]
    end

    def resource
      return definition[:resource] if definition[:resource]
      return name.delete_prefix("#{action}_") if definition[:action]

      name.split('_', 2)[1]
    end

    def boundaries
      definition[:boundaries] || []
    end

    def feature_category
      definition[:feature_category]
    end

    def available_for_tokens?
      definition[:available_for_tokens] || false
    end
  end
end
