# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ContainerRegistry::Protection::Concerns::TagRule, feature_category: :container_registry do
  using RSpec::Parameterized::TableSyntax

  # Create a test class that includes our service concern
  let(:test_class) do
    Class.new do
      include ContainerRegistry::Protection::Concerns::TagRule

      # Make the private methods public for testing
      public :protected_for_delete?, :has_tag_rules_for_delete?
    end
  end

  # Create an instance of the test class to use in our tests
  let(:service) { test_class.new }

  let_it_be(:project) { create(:project) }
  let_it_be(:current_user) { create(:user) }

  shared_examples 'checking mutable tag protection rules' do
    let(:has_tag_rules) { true }

    before do
      allow(project).to receive(:has_container_registry_protected_tag_rules?)
        .with(action: 'delete', access_level: anything, include_immutable: false)
        .and_return(has_tag_rules)
    end

    context 'when project has matching tag rules for delete and access level' do
      let(:has_tag_rules) { true }

      it { is_expected.to be(true) }

      context 'when current_user is an admin', :enable_admin_mode do
        let(:current_user) { build_stubbed(:admin) }

        it { is_expected.to be(false) }
      end
    end

    context 'when project has no matching tag rules for delete and access level' do
      let(:has_tag_rules) { false }

      it { is_expected.to be(false) }
    end
  end

  describe '#has_tag_rules_for_delete?' do
    subject(:check_for_tag_rules) { service.has_tag_rules_for_delete?(project: project, current_user: current_user) }

    context 'when project has immutable tag rules' do
      before_all do
        create(:container_registry_protection_tag_rule, :immutable, project: project)
      end

      it { is_expected.to be(true) }

      context 'when current_user is an admin', :enable_admin_mode do
        let(:current_user) { build_stubbed(:admin) }

        it { is_expected.to be(true) }
      end

      context 'when immutable tags feature flag is disabled' do
        before do
          stub_feature_flags(container_registry_immutable_tags: false)
        end

        it_behaves_like 'checking mutable tag protection rules'
      end
    end

    context 'when project has no immutable tag rules' do
      before_all do
        project.container_registry_protection_tag_rules.delete_all
      end

      it_behaves_like 'checking mutable tag protection rules'
    end

    describe 'passing of the correct access level' do
      where(:user_role, :expected_access_level) do
        :guest      | Gitlab::Access::GUEST
        :reporter   | Gitlab::Access::REPORTER
        :developer  | Gitlab::Access::DEVELOPER
        :maintainer | Gitlab::Access::MAINTAINER
        :owner      | Gitlab::Access::OWNER
      end

      with_them do
        before do
          project.send(:"add_#{user_role}", current_user)
        end

        it 'passes the correct access level' do
          expect(project).to receive(:has_container_registry_protected_tag_rules?)
            .with(action: 'delete', access_level: expected_access_level, include_immutable: false)

          check_for_tag_rules
        end
      end
    end
  end

  describe '#protected_for_delete?' do
    subject(:protected_by_rules) { service.protected_for_delete?(project: project, current_user: current_user) }

    before do
      allow(service).to receive(:has_tag_rules_for_delete?).with(project: project,
        current_user: current_user).and_return(has_tag_rules)
    end

    context 'when project has no tag rules for delete' do
      let(:has_tag_rules) { false }

      it { is_expected.to be(false) }
    end

    context 'when project has tag rules for delete' do
      let(:has_tags) { true }
      let(:has_tag_rules) { true }

      before do
        allow(project).to receive(:has_container_registry_tags?).and_return(has_tags)
      end

      it { is_expected.to be(true) }

      context 'when project has no container registry tags' do
        let(:has_tags) { false }

        it { is_expected.to be(false) }
      end
    end
  end
end
