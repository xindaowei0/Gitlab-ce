# frozen_string_literal: true

module Import
  module ImportUser
    class CreateService < ::BaseService
      include Gitlab::Utils::StrongMemoize

      attr_reader :current_user, :group_id

      def initialize(current_user, group_id)
        @current_user = current_user
        @group_id = group_id
      end

      def execute
        return error(error_messages[:invalid_group], :forbidden) unless root_group?
        return error(error_messages[:no_permission], :forbidden) unless can_create_import_user?
        return error(error_messages[:import_user_exists], :forbidden) if import_user_exists?

        user = create_user

        return error(user.errors.full_messages.to_sentence, :bad_request) unless user.persisted?

        success(user)
      end

      private

      def create_user
        ::Users::ImportUser::AuthorizedCreateService.new(current_user, user_params).execute
      end

      def group
        Group.id_in(group_id).first
      end
      strong_memoize_attr :group

      def username_prefix
        "import_user_group_#{group.id}"
      end

      def user_params
        {
          name: 'Import User',
          email: email,
          username: username_and_email_generator.username,
          user_type: :import_user,
          external: false,
          skip_confirmation: true,
          organization_id: group.organization_id,
          provisioned_by_group_id: group.id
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

      def root_group?
        return false unless group
        return false unless group.root?

        true
      end

      def can_create_import_user?
        return false unless group

        can?(current_user, :admin_group, group)
      end

      def import_user_exists?
        group.import_user.first.present?
      end

      def error_messages
        {
          no_permission: s_('Import|User does not have permission to create an import user.'),
          invalid_group: s_('Import|Group id should be of a root group.'),
          import_user_exists: s_('Import|Import user for this root group already exists.')
        }
      end
    end
  end
end
