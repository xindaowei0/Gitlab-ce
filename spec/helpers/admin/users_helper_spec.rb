# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Admin::UsersHelper, feature_category: :user_management do
  let_it_be(:default_organization) { create(:organization, :default) } # rubocop:disable RSpec/FactoryBot/AvoidCreate -- spec needs organization persisted to database

  describe 'new_user_organization_field_app_data' do
    subject { Gitlab::Json.parse(helper.new_user_organization_field_app_data) }

    context 'when instance only has default organization' do
      it do
        is_expected.to eq({
          'has_organizations_excluding_default' => false,
          'default_organization' => {
            'id' => default_organization.id,
            'name' => default_organization.name,
            'avatar_url' => default_organization.avatar_url(size: 128)
          }
        })
      end
    end

    context 'when instance has organizations other than the default organization' do
      let_it_be(:organization) { create(:organization) } # rubocop:disable RSpec/FactoryBot/AvoidCreate -- spec needs organization persisted to database

      it do
        is_expected.to eq({
          'has_organizations_excluding_default' => true,
          'default_organization' => {
            'id' => default_organization.id,
            'name' => default_organization.name,
            'avatar_url' => default_organization.avatar_url(size: 128)
          }
        })
      end
    end
  end
end
