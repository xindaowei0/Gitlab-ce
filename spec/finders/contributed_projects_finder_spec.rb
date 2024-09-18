# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ContributedProjectsFinder, feature_category: :groups_and_projects do
  let_it_be(:user) { create(:user) }
  let_it_be(:user_2) { create(:user) }
  let_it_be(:public_project) { create(:project, :public) }
  let_it_be(:private_project) { create(:project, :private) }
  let_it_be(:internal_project) { create(:project, :internal) }

  let(:params) { {} }
  let(:source_user) { user }
  let(:current_user) { user_2 }
  let(:finder) { described_class.new(user: source_user, current_user: current_user, params: params) }

  let(:default_ordering) { [internal_project, private_project, public_project] }

  before_all do
    private_project.add_maintainer(user)
    private_project.add_developer(user_2)
    public_project.add_maintainer(user)

    travel_to(4.hours.from_now) { create(:push_event, project: private_project, author: user) }
    travel_to(3.hours.from_now) { create(:push_event, project: internal_project, author: user) }
    travel_to(2.hours.from_now) { create(:push_event, project: public_project, author: user) }
  end

  context 'when order_by is specified' do
    let(:params) { { order_by: 'latest_activity_desc' } }

    subject { finder.execute }

    it { is_expected.to eq([private_project, internal_project, public_project]) }
  end

  describe 'activity without a current user' do
    let(:current_user) { nil }

    it 'does only return public projects' do
      projects = finder.execute
      expect(projects).to match_array([public_project])
    end

    context 'when ignore_visibility is true' do
      let(:params) { { ignore_visibility: true } }

      it 'returns all projects' do
        projects = finder.execute
        expect(projects).to eq(default_ordering)
      end
    end
  end

  describe 'activity with a current user' do
    subject { finder.execute }

    it { is_expected.to eq(default_ordering) }
  end

  context 'user with private profile' do
    let_it_be(:private_user) { create(:user, private_profile: true) }
    let_it_be(:push_event) { create(:push_event, project: public_project, author: private_user) }

    let(:source_user) { private_user }

    before_all do
      public_project.add_maintainer(private_user)
    end

    it 'does not return contributed projects' do
      projects = finder.execute

      expect(projects).to be_empty
    end
  end
end
