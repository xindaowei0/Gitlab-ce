# frozen_string_literal: true

RSpec.shared_context 'with user owned organizations' do
  let_it_be(:solo_owned_organizations) do
    create_list(:organization_owner, 2, user: organization_owner).map(&:organization)
  end

  let_it_be(:multi_owned_organization) do
    create(:organization, organization_users: [
      create(:organization_owner, user: organization_owner),
      create(:organization_owner, user: create(:user))
    ])
  end

  let_it_be(:all_owned_organizations) { solo_owned_organizations + [multi_owned_organization] }
end
