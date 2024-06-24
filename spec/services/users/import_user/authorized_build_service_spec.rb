# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Users::ImportUser::AuthorizedBuildService, feature_category: :importers do
  let_it_be(:group) { create(:group) }
  let_it_be(:user) { create(:user) }

  describe '#execute' do
    it 'builds import user and sets provisioned_by_group_id' do
      params = {
        name: 'Import User',
        email: 'import_user@example.com',
        username: 'import_user',
        user_type: 'import_user',
        skip_confirmation: true,
        provisioned_by_group_id: group.id
      }

      service = described_class.new(user, params)

      user = service.execute

      expect(user).to be_present
      expect(user).to be_confirmed
      expect(user).not_to be_external
      expect(user.user_type).to be('import_user')

      expect(user.provisioned_by_group_id).to eq(group.id)
    end

    context 'when user signup cap is set' do
      it 'builds import user' do
        allow(Gitlab::CurrentSettings).to receive(:new_user_signups_cap).and_return(0)

        params = {
          name: 'Import User',
          email: 'import_user@example.com',
          username: 'import_user',
          user_type: 'import_user'
        }

        service = described_class.new(user, params)
        user = service.execute

        expect(user).to be_active
      end
    end
  end
end
