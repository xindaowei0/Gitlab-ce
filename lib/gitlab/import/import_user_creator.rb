# frozen_string_literal: true

module Gitlab
  module Import
    class ImportUserCreator
      include Gitlab::Utils::StrongMemoize

      NoRootGroupError = Class.new(StandardError)
      PermissionError = Class.new(StandardError)
      UserCreationError = Class.new(StandardError)

      attr_reader :current_user, :portable

      def initialize(current_user, portable)
        @current_user = current_user
        @portable = portable
      end

      def execute
        raise NoRootGroupError, 'Portable has no root group' unless portable_has_root_group?
        raise PermissionError, 'User not allowed to create import user' unless can_create_import_user?

        return import_user if import_user

        user = create_user

        raise UserCreationError, user.errors.full_messages.to_sentence unless user.persisted?

        user
      end

      private

      def create_user
        ::Users::ImportUser::AuthorizedCreateService.new(current_user, user_params).execute
      end

      def portable_has_root_group?
        return false unless portable.root_ancestor

        portable.root_ancestor.group_namespace?
      end

      def username_prefix
        "import_user_group_#{root_group.id}"
      end

      def user_params
        {
          name: 'Import User',
          email: email,
          username: username_and_email_generator.username,
          user_type: :import_user,
          external: false,
          skip_confirmation: true,
          organization_id: root_group.organization_id,
          provisioned_by_group_id: root_group.id
        }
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

      def root_group
        portable.root_ancestor
      end
      strong_memoize_attr :root_group

      def can_create_import_user?
        return false unless root_group

        ::Ability.allowed?(current_user, :admin_group, root_group)
      end

      def import_user
        root_group.import_user
      end
    end
  end
end
