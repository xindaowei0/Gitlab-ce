# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe EnableProjectStudioForEarlyAccessParticipants, feature_category: :navigation do
  let(:migration) { described_class.new }
  let(:user_preferences) { table(:user_preferences) }
  let(:users) { table(:users) }
  let(:organizations) { table(:organizations) }

  let(:organization) { organizations.create!(path: 'org') }
  let!(:eap_participant) do
    users.create!(email: 'eap_participant@example.com', username: 'eap_participant', projects_limit: 10,
      organization_id: organization.id)
  end

  let!(:standard_user) do
    users.create!(email: 'standard_user@example.com', username: 'standard_user', projects_limit: 10,
      organization_id: organization.id)
  end

  let!(:eap_participant_preference) do
    user_preferences.create!(user_id: eap_participant.id, early_access_program_participant: true)
  end

  let!(:standard_user_preference) do
    user_preferences.create!(user_id: standard_user.id, early_access_program_participant: false)
  end

  describe '#up' do
    context 'when on GitLab.com', :saas do
      it 'enables project_studio_enabled for Early Access Program participants' do
        expect { migration.up }.to change {
          user_preferences.where(project_studio_enabled: true).count
        }.from(0).to(1)

        expect(eap_participant_preference.reload.project_studio_enabled).to be true
        expect(standard_user_preference.reload.project_studio_enabled).to be false
      end
    end

    context 'when not on GitLab.com' do
      it 'does not change any user preferences' do
        expect { migration.up }.not_to change {
          user_preferences.where(project_studio_enabled: true).count
        }

        expect(eap_participant_preference.reload.project_studio_enabled).to be false
        expect(standard_user_preference.reload.project_studio_enabled).to be false
      end
    end
  end

  describe '#down' do
    it 'is a no-op' do
      expect { migration.down }.not_to change {
        user_preferences.where(project_studio_enabled: true).count
      }
    end
  end
end
