# frozen_string_literal: true

# This Service takes an authentication token of multiple types, and will
# call a RevokeService for it if the token has access to the group or
# any of the group's descendants.
#
# If the token provided has access to the group and is revoked, it will
# be returned by the service with a :success status.
# If the token type is not supported, if the token doesn't have access
# to the group, or if any error occurs, a generic :failure status is
# returned.
#
# This Service does not create logs or Audit events. Those can be found
# at the API layer or in specific RevokeServices.
#
# This Service returns a ServiceResponse and will:
#   - include the token object at payload[:token]
#   - the token's class at payload[:type]
module Groups # rubocop:disable Gitlab/BoundedContexts -- This service is strictly related to groups
  class AgnosticTokenRevocationService < Groups::BaseService
    AUDIT_SOURCE = :group_token_revocation_service

    attr_reader :revocable

    def initialize(group, current_user, plaintext)
      @group = group
      @current_user = current_user
      @plaintext = plaintext.to_s
    end

    def execute
      return error("Feature not enabled") unless Feature.enabled?(:group_agnostic_token_revocation, group)
      return error("Group cannot be a subgroup") if group.subgroup?
      return error("Unauthorized") unless can?(current_user, :admin_group, group)

      # Determine the type of token
      if plaintext.start_with?(Gitlab::CurrentSettings.current_application_settings.personal_access_token_prefix,
        'glpat-')
        @revocable = PersonalAccessToken.find_by_token(plaintext)
        return error('PAT not found') unless revocable

        handle_personal_access_token
      elsif plaintext.start_with?(DeployToken::DEPLOY_TOKEN_PREFIX)
        @revocable = DeployToken.find_by_token(plaintext)
        return error('DeployToken not found') unless revocable && revocable.group_type?

        handle_deploy_token
      elsif plaintext.start_with?(User::FEED_TOKEN_PREFIX)
        @revocable = User.find_by_feed_token(plaintext)
        return error('Feed Token not found') unless revocable

        handle_feed_token
      else
        error('Unsupported token type')
      end
    end

    private

    attr_reader :plaintext, :group, :current_user

    def success(revocable, type, presenter: nil)
      presenter ||= type
      ServiceResponse.success(
        message: "#{type} is revoked",
        payload: {
          revocable: revocable,
          type: type,
          presenter: presenter
        }
      )
    end

    def error(message)
      ServiceResponse.error(message: message)
    end

    def handle_personal_access_token
      if user_has_group_membership?(revocable.user)
        # Only revoke active tokens. (Ignore expired tokens)
        if revocable.active?
          ::PersonalAccessTokens::RevokeService.new(
            current_user,
            token: revocable,
            source: AUDIT_SOURCE
          ).execute
        end

        # Always validate that, if we're returning token info, it
        # has been successfully revoked
        return success(revocable, 'PersonalAccessToken') if revocable.reset.revoked?
      end

      # If we get here the token exists but either:
      #  - didn't belong to the group or descendants
      #  - did, but was already expired
      #  - does and is active, but revocation failed for some reason
      error('PAT revocation failed')
    end

    # Validate whether the user has access to a group or any of its
    # descendants. Includes membership that might not be active, but
    # could be later, e.g. bans. Includes membership of non-human
    # users.
    def user_has_group_membership?(user)
      ::GroupMember
        .with_user(user)
        .with_source_id(group.self_and_descendants)
        .any? ||
        ::ProjectMember
        .with_user(user)
        .in_namespaces(group.self_and_descendants)
        .any?
    end

    def handle_deploy_token
      if group.self_and_descendants.include?(revocable.group)
        if revocable.active?
          service = ::Groups::DeployTokens::RevokeService.new(
            revocable.group,
            current_user,
            { id: revocable.id }
          )

          service.source = AUDIT_SOURCE
          service.execute
        end

        return success(revocable, 'DeployToken') if revocable.reset.revoked?
      end

      error('DeployToken revocation failed')
    end

    def handle_feed_token
      if user_has_group_membership?(revocable)
        current_token = revocable.feed_token

        # `#execute!` will raise an error for us if the update fails
        Users::UpdateService.new(current_user, user: revocable).execute!(&:reset_feed_token!)

        # Always validate that, if we're returning token info, it
        # has been successfully revoked. Feed tokens can only be rotated
        # so we check that the old and new value are different.
        token_changed = !ActiveSupport::SecurityUtils.secure_compare(current_token, revocable.reset.feed_token)

        return success(revocable, 'FeedToken', presenter: 'UserSafe') if token_changed
      end

      # If we get here the feed token exists but either:
      #  - the user didn't belong to the group or descendants
      #  - rotation failed for some reason
      error('Feed token revocation failed')
    end
  end
end
