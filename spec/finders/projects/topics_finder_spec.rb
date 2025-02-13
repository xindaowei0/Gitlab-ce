# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Projects::TopicsFinder, :with_current_organization, feature_category: :groups_and_projects do
  let_it_be(:namespace) { create(:namespace, organization: current_organization) }
  let_it_be(:user) { create(:user, namespace: namespace) }

  let_it_be(:topic1) { create(:topic, name: 'topicB', organization: current_organization) }
  let_it_be(:topic2) { create(:topic, name: 'topicC', organization: current_organization) }
  let_it_be(:topic3) { create(:topic, name: 'topicA', organization: current_organization) }

  let_it_be(:project1) { create(:project, :public, namespace: user.namespace, topic_list: 'topicC, topicA, topicB') }
  let_it_be(:project2) { create(:project, :public, namespace: user.namespace, topic_list: 'topicC, topicA') }
  let_it_be(:project3) { create(:project, :public, namespace: user.namespace, topic_list: 'topicC') }

  describe '#execute' do
    it 'returns topics' do
      topics = described_class.new(user, organization_id: current_organization.id).execute

      expect(topics).to eq([topic2, topic3, topic1])
    end

    context 'filter by name' do
      using RSpec::Parameterized::TableSyntax

      where(:search, :result) do
        'topic'  | %w[topicC topicA topicB]
        'pic'    | %w[topicC topicA topicB]
        'B'      | %w[]
        'cB'     | %w[]
        'icB'    | %w[topicB]
        'topicA' | %w[topicA]
        'topica' | %w[topicA]
      end

      with_them do
        it 'returns filtered topics' do
          topics = described_class.new(
            user,
            params: { search: search },
            organization_id: current_organization.id
          ).execute

          expect(topics.map(&:name)).to eq(result)
        end
      end
    end

    context 'filter by without_projects' do
      let_it_be(:topic4) { create(:topic, name: 'unassigned topic', organization: current_organization) }

      it 'returns topics without assigned projects' do
        topics = described_class.new(
          user,
          params: { without_projects: true },
          organization_id: current_organization.id
        ).execute

        expect(topics).to contain_exactly(topic4)
      end

      it 'returns topics without assigned projects' do
        topics = described_class.new(
          user,
          params: { without_projects: false },
          organization_id: current_organization.id
        ).execute

        expect(topics).to contain_exactly(topic1, topic2, topic3, topic4)
      end
    end

    context 'filter by visible_projects_only' do
      let_it_be(:topic) { create(:topic, name: 'topicD', organization: current_organization) }
      let_it_be(:public_project) { create(:project, :public, topics: [topic], organization: current_organization) }
      let_it_be(:private_project) { create(:project, :private, topics: [topic], organization: current_organization) }
      let_it_be(:current_user) { create(:user) }

      let(:finder) do
        described_class.new(
          current_user,
          params: { search: topic.name, visible_projects_only: true },
          organization_id: current_organization.id
        )
      end

      it 'returns topics with only public projects counted' do
        topics = finder.execute
        expect(topics.first).to have_attributes(total_projects_count: 1)
      end

      context 'with access to private projects' do
        let_it_be(:visible_private_project) do
          create(:project, :private, topics: [topic], organization: current_organization)
        end

        before_all do
          create(:project_member, :developer, user: current_user, project: visible_private_project)
        end

        it 'counts public and user-visible private projects' do
          topics = finder.execute
          expect(topics.first).to have_attributes(total_projects_count: 2)
        end
      end
    end
  end
end
