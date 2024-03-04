# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::UpdateSecurityPolicyBotAvatar, feature_category: :security_policy_management do
  let(:users) { table(:users) }

  let(:security_policy_bot_user) do
    described_class::User.create!(user_type: HasUserType::USER_TYPES[:security_policy_bot],
      projects_limit: 0,
      email: 'security_policy_bot@example.com',
      avatar: nil)
  end

  let(:human_user) do
    users.create!(user_type: HasUserType::USER_TYPES[:human],
      projects_limit: 0,
      email: 'human@example.com',
      avatar: nil)
  end

  let(:security_policy_bot_user_with_avatar) do
    described_class::User.create!(user_type: HasUserType::USER_TYPES[:security_policy_bot],
      projects_limit: 0,
      email: 'security_policy_bot_2@example.com',
      avatar: 'test.png')
  end

  let(:table_name) { :users }
  let(:batch_column) { :id }
  let(:sub_batch_size) { 2 }
  let(:pause_ms) { 0 }

  let(:migration) do
    described_class.new(
      start_id: security_policy_bot_user.id, end_id: human_user.id,
      batch_table: table_name, batch_column: batch_column,
      sub_batch_size: sub_batch_size, pause_ms: pause_ms,
      connection: ApplicationRecord.connection
    )
  end

  subject(:perform_migration) do
    migration.perform
  end

  describe '#perform' do
    it 'updates the avatar for security_policy_bot users' do
      perform_migration

      expect(security_policy_bot_user.reload.avatar.file).not_to be_nil
    end

    it 'does not update the avatar for the other types of users' do
      perform_migration

      expect(human_user.reload.avatar).to be_nil
    end

    it 'does not update the avatar if it already exists' do
      expect { perform_migration }.not_to change { security_policy_bot_user_with_avatar.reload.updated_at }
    end
  end
end
