# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillFinishOnboardingForGroupSaml, feature_category: :onboarding do
  let(:users) { table(:users) }
  let(:identities) { table(:identities) }

  let(:first_user) { users.create!(email: 'user1@example.com', projects_limit: 0, onboarding_in_progress: true) }
  let!(:first_user_identity) { identities.create!(user_id: first_user.id, provider: 'group_saml') }

  let(:user_with_identity_not_group_saml) do
    users.create!(email: 'user2@example.com', projects_limit: 0, onboarding_in_progress: true)
  end

  let!(:non_group_saml_identity) { identities.create!(user_id: user_with_identity_not_group_saml.id, provider: 'foo') }

  let(:last_user_no_identity) do
    users.create!(email: 'user3@example.com', projects_limit: 0, onboarding_in_progress: true)
  end

  subject(:migration) do
    described_class.new(
      start_id: first_user.id,
      end_id: last_user_no_identity.id,
      batch_table: :users,
      batch_column: :id,
      sub_batch_size: 100,
      pause_ms: 0,
      connection: ApplicationRecord.connection
    )
  end

  describe '#perform' do
    it 'updates the correct data' do
      migration.perform

      expect(first_user.reload.onboarding_in_progress).to be(false)
      expect(user_with_identity_not_group_saml.reload.onboarding_in_progress).to be(true)
      expect(last_user_no_identity.reload.onboarding_in_progress).to be(true)
    end
  end
end
