# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Users::ImportUser::AuthorizedCreateService, feature_category: :importers do
  let(:user) { create(:user) }
  let(:email) { 'import_user@example.com' }
  let(:group) { create(:group) }

  subject(:service) { described_class.new(user, params) }

  describe '#execute' do
    context 'with an admin user' do
      context 'when required parameters are provided' do
        let(:params) do
          {
            name: 'Import User',
            email: email,
            username: 'import_user',
            user_type: :import_user,
            external: false,
            skip_confirmation: true,
            organization_id: group.organization_id,
            provisioned_by_group_id: group.id
          }
        end

        it 'returns a persisted import user' do
          user = service.execute

          expect(user).to be_persisted
          expect(user).to be_confirmed
          expect(user.user_detail).to be_present
          expect(user.user_type).to eq('import_user')
          expect(user.provisioned_by_group_id).to eq(group.id)
        end

        it 'does not send a notification email' do
          expect(service).not_to receive(:notification_service)

          service.execute
        end
      end
    end
  end
end
