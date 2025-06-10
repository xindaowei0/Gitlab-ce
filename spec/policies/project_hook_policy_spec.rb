# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ProjectHookPolicy, feature_category: :not_owned do # rubocop:todo RSpec/FeatureCategory -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  let_it_be(:user) { create(:user) }

  let(:hook) { create(:project_hook) }

  subject(:policy) { described_class.new(user, hook) }

  context 'when the user is not a maintainer' do
    before do
      hook.project.add_developer(user)
    end

    it "cannot read and admin web-hooks" do
      expect(policy).to be_disallowed(:read_web_hook)
      expect(policy).to be_disallowed(:admin_web_hook)
    end
  end

  context 'when the user is a maintainer' do
    before do
      hook.project.add_maintainer(user)
    end

    it "can read and admin web-hooks" do
      expect(policy).to be_allowed(:read_web_hook)
      expect(policy).to be_allowed(:admin_web_hook)
    end
  end
end
