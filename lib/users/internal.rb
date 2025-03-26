# frozen_string_literal: true

module Users
  class Internal
    class << self
      # Return (create if necessary) the ghost user. The ghost user
      # owns records previously belonging to deleted users.
      def ghost(organization = nil)
        organization = fetch_organization(organization)

        email = 'ghost%s@example.com'
        unique_internal(user_type: :ghost, username: 'ghost', organization: organization, email_pattern: email) do |u|
          u.bio = _('This is a "Ghost User", created to hold all issues authored by users that have ' \
                    'since been deleted. This user cannot be removed.')
          u.name = 'Ghost User'
        end
      end

      def alert_bot(organization = nil)
        organization = fetch_organization(organization)
        email_pattern = "alert%s@#{Settings.gitlab.host}"

        unique_internal(
          user_type: :alert_bot,
          username: 'alert-bot',
          organization: organization,
          email_pattern: email_pattern
        ) do |u|
          u.bio = 'The GitLab alert bot'
          u.name = 'GitLab Alert Bot'
          u.avatar = bot_avatar(image: 'alert-bot.png')
          u.confirmed_at = Time.zone.now
          u.private_profile = true
        end
      end

      def migration_bot(organization = nil)
        organization = fetch_organization(organization)
        email_pattern = "noreply+gitlab-migration-bot%s@#{Settings.gitlab.host}"

        unique_internal(
          user_type: :migration_bot,
          username: 'migration-bot',
          organization: organization,
          email_pattern: email_pattern
        ) do |u|
          u.bio = 'The GitLab migration bot'
          u.name = 'GitLab Migration Bot'
          u.confirmed_at = Time.zone.now
          u.private_profile = true
        end
      end

      def security_bot(organization = nil)
        organization = fetch_organization(organization)
        email_pattern = "security-bot%s@#{Settings.gitlab.host}"

        unique_internal(
          user_type: :security_bot,
          username: 'GitLab-Security-Bot',
          organization: organization,
          email_pattern: email_pattern
        ) do |u|
          u.bio = 'System bot that monitors detected vulnerabilities for solutions ' \
                  'and creates merge requests with the fixes.'
          u.name = 'GitLab Security Bot'
          u.avatar = bot_avatar(image: 'security-bot.png')
          u.confirmed_at = Time.zone.now
          u.private_profile = true
        end
      end

      def support_bot(organization = nil)
        organization = fetch_organization(organization)
        email_pattern = "support%s@#{Settings.gitlab.host}"

        unique_internal(
          user_type: :support_bot,
          username: 'support-bot',
          organization: organization,
          email_pattern: email_pattern
        ) do |u|
          u.bio = 'The GitLab support bot used for Service Desk'
          u.name = 'GitLab Support Bot'
          u.avatar = bot_avatar(image: 'support-bot.png')
          u.confirmed_at = Time.zone.now
          u.private_profile = true
        end
      end

      # Checks against this bot are now included in every issue and work item
      # detail and list page rendering and in GraphQL queries (especially for determining
      # the web_url of an issue/work item).
      def support_bot_id(organization = nil)
        support_bot(organization).id
      end

      def automation_bot(organization = nil)
        organization = fetch_organization(organization)
        email_pattern = "automation%s@#{Settings.gitlab.host}"

        unique_internal(
          user_type: :automation_bot,
          username: 'automation-bot',
          organization: organization,
          email_pattern: email_pattern
        ) do |u|
          u.bio = 'The GitLab automation bot used for automated workflows and tasks'
          u.name = 'GitLab Automation Bot'
          u.avatar = bot_avatar(image: 'support-bot.png') # todo: add an avatar for automation-bot
          u.confirmed_at = Time.zone.now
          u.private_profile = true
        end
      end

      def llm_bot(organization = nil)
        organization = fetch_organization(organization)
        email_pattern = "llm-bot%s@#{Settings.gitlab.host}"

        unique_internal(
          user_type: :llm_bot,
          username: 'GitLab-Llm-Bot',
          organization: organization,
          email_pattern: email_pattern
        ) do |u|
          u.bio = 'The Gitlab LLM bot used for fetching LLM-generated content'
          u.name = 'GitLab LLM Bot'
          u.avatar = bot_avatar(image: 'support-bot.png') # todo: add an avatar for llm-bot
          u.confirmed_at = Time.zone.now
          u.private_profile = true
        end
      end

      def duo_code_review_bot(organization = nil)
        organization = fetch_organization(organization)
        email_pattern = "gitlab-duo%s@#{Settings.gitlab.host}"

        unique_internal(
          user_type: :duo_code_review_bot,
          username: 'GitLabDuo',
          organization: organization,
          email_pattern: email_pattern
        ) do |u|
          u.bio = 'GitLab Duo bot for handling AI tasks'
          u.name = 'GitLab Duo'
          u.avatar = bot_avatar(image: 'duo-bot.png')
          u.confirmed_at = Time.zone.now
          u.private_profile = true
        end
      end

      def admin_bot(organization = nil)
        organization = fetch_organization(organization)
        email_pattern = "admin-bot%s@#{Settings.gitlab.host}"

        unique_internal(
          user_type: :admin_bot,
          username: 'GitLab-Admin-Bot',
          organization: organization,
          email_pattern: email_pattern
        ) do |u|
          u.bio = 'Admin bot used for tasks that require admin privileges'
          u.name = 'GitLab Admin Bot'
          u.avatar = bot_avatar(image: 'admin-bot.png')
          u.admin = true
          u.confirmed_at = Time.zone.now
          u.private_profile = true
        end
      end

      def bot_avatar(image:)
        Rails.root.join('lib', 'assets', 'images', 'bot_avatars', image).open
      end

      private

      # rubocop:disable CodeReuse/ActiveRecord

      def fetch_organization(passed_object)
        return passed_object if passed_object.is_a?(Organizations::Organization)

        Gitlab::AppLogger.info(
          "Internal user requested without organization"
        )

        Organizations::Organization.default_organization
      end

      # NOTE: This method is patched in spec/spec_helper.rb to allow use of exclusive lease in RSpec's
      # :before_all scope to keep the specs DRY.
      def unique_internal(user_type:, username:, email_pattern:, organization:, &block)
        organization.users.where(user_type: user_type).first ||
          create_unique_internal(
            user_type: user_type,
            username: username,
            email_pattern: email_pattern,
            organization: organization,
            &block
          )
      end

      def create_unique_internal(user_type:, username:, email_pattern:, organization:, &creation_block)
        # Since we only want a single one of these in an instance, we use an
        # exclusive lease to ensure than this block is never run concurrently.
        lease_key = "user:unique_internal:#{username}:#{organization.id}"
        lease = Gitlab::ExclusiveLease.new(lease_key, timeout: 1.minute.to_i)

        uuid = lease.try_obtain
        until uuid.present?
          # Keep trying until we obtain the lease. To prevent hammering Redis too
          # much we'll wait for a bit between retries.
          sleep(1)
          uuid = lease.try_obtain
        end

        # Recheck if the user is already present. One might have been
        # added between the time we last checked (first line of this method)
        # and the time we acquired the lock.
        scope = organization.users.where(user_type: user_type)
        existing_user = scope.model.uncached { scope.first }
        return existing_user if existing_user.present?

        uniquify = Gitlab::Utils::Uniquify.new

        username = uniquify.string(username) { |s| Namespace.by_path(s) }

        email = uniquify.string(->(n) { Kernel.sprintf(email_pattern, n) }) do |s|
          User.find_by_email(s)
        end

        user = User.where(user_type: user_type).build(
          username: username,
          email: email,
          &creation_block
        )

        user.assign_personal_namespace(organization)
        user.organizations << organization

        Users::UpdateService.new(user, user: user).execute(validate: false)
        user
      ensure
        Gitlab::ExclusiveLease.cancel(lease_key, uuid)
      end

      # rubocop:enable CodeReuse/ActiveRecord
    end
  end
end

Users::Internal.prepend_mod
