# frozen_string_literal: true

module Gitlab
  module Import
    class ImportUserCreator
      include Gitlab::Utils::StrongMemoize

      NoRootGroupError = Class.new(StandardError)
      PermissionError = Class.new(StandardError)

      attr_reader :current_user, :portable

      def initialize(current_user:, portable:)
        @current_user = current_user
        @portable = portable
      end

      def execute
        raise NoRootGroupError, 'Portable has no root group' unless root_ancestor
        raise PermissionError, 'User not allowed to create import user' unless can_create_import_user?

        return import_user if import_user

        User.transaction do
          user = create_user
          create_namespace_import_user(user)
          user
        end
      rescue ActiveRecord::RecordNotUnique => e
        ::Import::Framework::Logger.warn(
          message: 'Failed to create namespace_import_user',
          error: e.message
        )

        # Import user already exists, try finding it again
        import_user
      end

      private

      def create_user
        user = User.new(
          user_type: :import_user,
          name: 'Import User',
          username: username_and_email_generator.username,
          email: username_and_email_generator.email
        )

        user.assign_personal_namespace(Organizations::Organization.default_organization)
        user.save!
        user
      end

      def create_namespace_import_user(user)
        ::Import::NamespaceImportUser.create!(
          user_id: user.id,
          namespace_id: root_ancestor.id
        )
      end

      def email
        username_and_email_generator.email
      end

      def username_and_email_generator
        Gitlab::Utils::UsernameAndEmailGenerator.new(
          username_prefix: username_prefix,
          email_domain: "noreply.#{Gitlab.config.gitlab.host}"
        )
      end
      strong_memoize_attr :username_and_email_generator

      def portable_has_root_ancestor?
        portable.root_ancestor
      end

      def can_create_import_user?
        ::Ability.allowed?(current_user, :admin_namespace, root_ancestor)
      end

      def import_user
        root_ancestor.import_user
      end

      def root_ancestor
        portable.root_ancestor
      end

      def username_prefix
        "import_user_namespace_#{root_ancestor.id}"
      end
    end
  end
end
