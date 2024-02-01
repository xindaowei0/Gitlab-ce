# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::DataBuilder::ResourceAccessToken, feature_category: :system_access do
  let_it_be_with_reload(:user) { create(:user, :project_bot) }
  let(:event) { :expiring }
  let(:personal_access_token) { create(:personal_access_token, user: user) }
  let(:data) { described_class.build(personal_access_token, event, user, resource) }

  shared_examples 'includes standard data' do
    specify do
      expect(data[:object_attributes]).to have_key(:name)
      expect(data[:object_kind]).to eq('access_token')
      expect(data[:user]).to eq(user.hook_attrs)
    end
  end

  context 'when token belongs to a project' do
    let_it_be_with_reload(:resource) { build(:project) }
    let_it_be_with_reload(:project) { resource }

    before_all do
      resource.add_developer(user)
    end

    it_behaves_like 'includes standard data'
    it_behaves_like 'project hook data'

    it "contains project data" do
      expect(data).to have_key(:project)
      expect(data[:event_name]).to eq("expiring_access_token")
    end
  end

  context 'when token belongs to a group' do
    let_it_be_with_reload(:resource) { build(:group) }

    before_all do
      resource.add_developer(user)
    end

    it_behaves_like 'includes standard data'

    it "contains group data" do
      expect(data).to have_key(:group)
      expect(data[:event_name]).to eq("expiring_access_token")
    end
  end
end
