# frozen_string_literal: true

module Authz
  module PermissionGroups
    class Assignable
      include Authz::Concerns::YamlPermission

      BASE_PATH = 'config/authz/permission_groups/assignable_permissions'

      class << self
        def all_permissions
          definitions.flat_map(&:permissions)
        end

        def for_permission(permission)
          definitions.filter { |a| a.permissions.include?(permission) }
        end

        private

        def definitions
          all.values
        end

        def config_path
          Rails.root.join(BASE_PATH, '**/*.yml')
        end
      end

      def permissions
        definition[:permissions].map(&:to_sym).uniq
      end

      def category
        file_path_parts[2].presence || feature_category
      end
    end
  end
end
