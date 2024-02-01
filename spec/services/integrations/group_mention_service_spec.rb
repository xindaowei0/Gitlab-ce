# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Integrations::GroupMentionService, feature_category: :integrations do
  subject(:execute) { described_class.new(mentionable, hook_data: hook_data, is_confidential: is_confidential).execute }

  let_it_be(:author) { create(:user) }
  let_it_be(:member) { create(:user) }
  let_it_be(:group) { create(:group) }
  let_it_be(:public_project_with_group) { create(:project, :public) }
  let_it_be(:public_project_without_group) { create(:project, :public) }
  let_it_be(:private_project_with_group) { create(:project, :private) }
  let_it_be(:private_project_without_group) { create(:project, :private) }

  before_all do
    group.add_developer(member)
    create(:project_group_link, :developer, project: public_project_with_group, group: group)
    create(:project_group_link, :developer, project: private_project_with_group, group: group)
  end

  before do
    allow(mentionable).to receive(:referenced_groups).with(author).and_return([group])
  end

  shared_examples 'public_group_mention_hooks' do
    specify do
      expect(group).to receive(:execute_integrations).with(anything, :group_mention_hooks)
      expect(group).not_to receive(:execute_integrations).with(anything, :group_confidential_mention_hooks)
      expect(execute).to be_success
    end
  end

  shared_examples 'confidential_group_mention_hooks' do
    specify do
      expect(group).not_to receive(:execute_integrations).with(anything, :group_mention_hooks)
      expect(group).to receive(:execute_integrations).with(anything, :group_confidential_mention_hooks)
      expect(execute).to be_success
    end
  end

  shared_examples 'no_group_mention_hooks' do
    specify do
      expect(group).not_to receive(:execute_integrations).with(anything, :group_mention_hooks)
      expect(group).not_to receive(:execute_integrations).with(anything, :group_confidential_mention_hooks)
      expect(execute).to be_success
    end
  end

  shared_examples 'no_success' do
    specify do
      expect(group).not_to receive(:execute_integrations).with(anything, :group_mention_hooks)
      expect(group).not_to receive(:execute_integrations).with(anything, :group_confidential_mention_hooks)
      expect(execute).not_to be_success
    end
  end

  context 'for issue descriptions' do
    let(:hook_data) { mentionable.to_hook_data(author) }
    let(:is_confidential) { mentionable.confidential? }
    let(:mentionable) do
      create(:issue, confidential: issue_confidential, project: project, author: author,
        description: "@#{group.full_path}")
    end

    context 'in public projects without group access' do
      let(:project) { public_project_without_group }

      context 'in public issues' do
        let(:issue_confidential) { false }

        it_behaves_like 'public_group_mention_hooks'
      end

      context 'in confidential issues' do
        let(:issue_confidential) { true }

        it_behaves_like 'no_group_mention_hooks'
      end
    end

    context 'in public projects with group access' do
      let(:project) { public_project_with_group }

      context 'in public issues' do
        let(:issue_confidential) { false }

        it_behaves_like 'public_group_mention_hooks'
      end

      context 'in confidential issues' do
        let(:issue_confidential) { true }

        it_behaves_like 'confidential_group_mention_hooks'
      end
    end

    context 'in private projects without group access' do
      let(:project) { private_project_without_group }

      context 'in public issues' do
        let(:issue_confidential) { false }

        it_behaves_like 'no_group_mention_hooks'
      end

      context 'in confidential issues' do
        let(:issue_confidential) { true }

        it_behaves_like 'no_group_mention_hooks'
      end
    end

    context 'in private projects with group access' do
      let(:project) { private_project_with_group }

      context 'in public issues' do
        let(:issue_confidential) { false }

        it_behaves_like 'confidential_group_mention_hooks'
      end

      context 'in confidential issues' do
        let(:issue_confidential) { true }

        it_behaves_like 'confidential_group_mention_hooks'
      end
    end
  end

  context 'for merge request descriptions' do
    let(:hook_data) { mentionable.to_hook_data(author) }
    let(:is_confidential) { false }
    let(:mentionable) do
      create(:merge_request, source_project: project, target_project: project, author: author,
        description: "@#{group.full_path}")
    end

    context 'in public projects without group access' do
      let(:project) { public_project_without_group }

      it_behaves_like 'public_group_mention_hooks'
    end

    context 'in public projects with group access' do
      let(:project) { public_project_with_group }

      it_behaves_like 'public_group_mention_hooks'
    end

    context 'in private projects without group access' do
      let(:project) { private_project_without_group }

      it_behaves_like 'no_group_mention_hooks'
    end

    context 'in private projects with group access' do
      let(:project) { private_project_with_group }

      it_behaves_like 'confidential_group_mention_hooks'
    end
  end

  context 'for issue notes' do
    let(:hook_data) { Gitlab::DataBuilder::Note.build(mentionable, mentionable.author) }
    let(:is_confidential) { mentionable.confidential?(include_noteable: true) }
    let(:mentionable) do
      create(:note_on_issue, noteable: issue, confidential: note_confidential, project: project, author: author)
    end

    let(:issue) do
      create(:issue, confidential: issue_confidential, project: project, author: author,
        description: "@#{group.full_path}")
    end

    context 'in public projects without group access' do
      let(:project) { public_project_without_group }

      context 'in public issues' do
        let(:issue_confidential) { false }

        context 'for public notes' do
          let(:note_confidential) { false }

          it_behaves_like 'public_group_mention_hooks'
        end

        context 'for internal notes' do
          let(:note_confidential) { true }

          it_behaves_like 'no_group_mention_hooks'
        end
      end

      context 'in confidential issues' do
        let(:issue_confidential) { true }

        context 'for public notes' do
          let(:note_confidential) { false }

          it_behaves_like 'no_group_mention_hooks'
        end

        context 'for internal notes' do
          let(:note_confidential) { true }

          it_behaves_like 'no_group_mention_hooks'
        end
      end
    end

    context 'in public projects with group access' do
      let(:project) { public_project_with_group }

      context 'in public issues' do
        let(:issue_confidential) { false }

        context 'for public notes' do
          let(:note_confidential) { false }

          it_behaves_like 'public_group_mention_hooks'
        end

        context 'for internal notes' do
          let(:note_confidential) { true }

          it_behaves_like 'confidential_group_mention_hooks'
        end
      end

      context 'in confidential issues' do
        let(:issue_confidential) { true }

        context 'for public notes' do
          let(:note_confidential) { false }

          it_behaves_like 'confidential_group_mention_hooks'
        end

        context 'for internal notes' do
          let(:note_confidential) { true }

          it_behaves_like 'confidential_group_mention_hooks'
        end
      end
    end

    context 'in private projects without group access' do
      let(:project) { private_project_without_group }

      context 'in public issues' do
        let(:issue_confidential) { false }

        context 'for public notes' do
          let(:note_confidential) { false }

          it_behaves_like 'no_group_mention_hooks'
        end

        context 'for internal notes' do
          let(:note_confidential) { true }

          it_behaves_like 'no_group_mention_hooks'
        end
      end

      context 'in confidential issues' do
        let(:issue_confidential) { true }

        context 'for public notes' do
          let(:note_confidential) { false }

          it_behaves_like 'no_group_mention_hooks'
        end

        context 'for internal notes' do
          let(:note_confidential) { true }

          it_behaves_like 'no_group_mention_hooks'
        end
      end
    end

    context 'in private projects with group access' do
      let(:project) { private_project_with_group }

      context 'in public issues' do
        let(:issue_confidential) { false }

        context 'for public notes' do
          let(:note_confidential) { false }

          it_behaves_like 'confidential_group_mention_hooks'
        end

        context 'for internal notes' do
          let(:note_confidential) { true }

          it_behaves_like 'confidential_group_mention_hooks'
        end
      end

      context 'in confidential issues' do
        let(:issue_confidential) { true }

        context 'for public notes' do
          let(:note_confidential) { false }

          it_behaves_like 'confidential_group_mention_hooks'
        end

        context 'for internal notes' do
          let(:note_confidential) { true }

          it_behaves_like 'confidential_group_mention_hooks'

          context 'for groups with a Guest member' do
            let_it_be(:member_guest) { create(:user) }

            before_all do
              group.add_guest(member_guest)
            end

            it_behaves_like 'no_group_mention_hooks'
          end
        end
      end
    end
  end

  describe 'group mention limit' do
    let(:is_confidential) { false }
    let(:hook_data) { mentionable.to_hook_data(author) }

    let_it_be(:group_2) { create(:group) }
    let_it_be(:group_3) { create(:group) }
    let_it_be(:mentionable) { create(:issue, project: public_project_with_group, author: author) }

    before_all do
      create(:project_group_link, :developer, project: public_project_with_group, group: group_2)
      create(:project_group_link, :developer, project: public_project_with_group, group: group_3)
    end

    before do
      stub_const("#{described_class.name}::GROUP_MENTION_LIMIT", 2)
      allow(mentionable).to receive(:referenced_groups).with(author).and_return([group, group_2, group_3])
    end

    it 'triggers notifications for a limited number of groups' do
      expect(group).to receive(:execute_integrations).with(anything, :group_mention_hooks)
      expect(group_2).to receive(:execute_integrations).with(anything, :group_mention_hooks)
      expect(group_3).not_to receive(:execute_integrations)
      expect(execute).to be_success
    end

    context 'when the feature flag is disabled' do
      before do
        stub_feature_flags(group_mention_access_check: false)
      end

      it 'triggers notifications for only one group' do
        expect(group).to receive(:execute_integrations).with(anything, :group_mention_hooks)
        expect(group_2).not_to receive(:execute_integrations)
        expect(group_3).not_to receive(:execute_integrations)
        expect(execute).to be_success
      end
    end
  end

  context 'for invalid mentionables' do
    let_it_be(:mentionable) { Object.new }
    let_it_be(:hook_data) { {} }
    let_it_be(:is_confidential) { false }

    it_behaves_like 'no_success'

    it 'logs an error' do
      expect(Gitlab::IntegrationsLogger).to receive(:error).with('Mentionable without to_ability_name: Object')

      execute
    end
  end
end
