# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class UpdateSecurityPolicyBotAvatar < BatchedMigrationJob
      operation_name :update_security_policy_bot_avatar
      SECURITY_POLICY_BOT_USER_TYPE = 10

      scope_to ->(relation) do
        relation.where(user_type: SECURITY_POLICY_BOT_USER_TYPE)
                .where(avatar: nil)
      end

      feature_category :security_policy_management

      class User < ::ApplicationRecord
        self.table_name = 'users'
        include Avatarable
        include WithUploads

        def self.underscore
          'user'
        end
      end

      def perform
        each_sub_batch do |sub_batch|
          update_security_policy_bot_avatar(sub_batch)
        end
      end

      private

      def update_security_policy_bot_avatar(sub_batch)
        User.where(id: sub_batch.pluck(:id)).find_each do |user|
          user.avatar = Rails.root.join("lib/assets/images/bot_avatars/security-bot.png").open
          user.save!
        end
      end
    end
  end
end
