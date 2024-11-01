# frozen_string_literal: true

module Tooling
  module Danger
    module InternalUsers
      include ::Danger::Helpers

      INTERNAL_USERS_FILE = 'lib/users/internal.rb'
      DOCS_PATH = 'doc/administration/internal_users.md'

      BOT_METHODS = %w[
        ghost
        alert_bot
        migration_bot
        security_bot
        support_bot
        automation_bot
        llm_bot
        duo_code_review_bot
        admin_bot
      ].freeze

      BOT_USAGE_PATTERNS = [
        'Users::Internal',
        *BOT_METHODS.map { |method| "Users::Internal.#{method}" },
        'user_type:',
        *BOT_METHODS.map { |method| method.tr('_', '-') }
      ].freeze

      def suggest_mr_comment(changed_files)
        <<~SUGGEST_COMMENT
        This MR changes internal user behavior or usage.
        Please ensure [internal users documentation][#{DOCS_PATH}] is up to date.

        Changes:
        #{changed_files.map { |f| "- `#{f}" }.join("\n")}

        Consider documenting:
        - Any changes to internal user behavior or capabilities
        - New use cases or integrations
        - Changes in how bots may interact with GitLab and its features
        SUGGEST_COMMENT
      end

      def changed_files_with_internal_bots_usage
        helper.all_changed_files.select do |file|
          next if file == DOCS_PATH
          next true if file == INTERNAL_USERS_FILE

          content = project_helper.file_lines(file)
          next unless content

          BOT_USAGE_PATTERNS.any? { |pattern| content.include?(pattern) }
        end
      end

      def bot_behavior_changed?
        changed_files = changed_files_with_internal_bots_usage
        !changed_files.empty? && !helper.all_changed_files.include?(DOCS_PATH)
      end

      def add_comment_for_internal_users_changes
        changed_files = changed_files_with_internal_bots_usage
        return unless changed_files.any? && !helper.all_changed_files.include?(DOCS_PATH)

        warn(suggest_mr_comment(changed_files))
      end
    end
  end
end
