# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ContainerRepositoryPolicy, feature_category: :container_registry do
  include AdminModeHelper

  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project, creator: user) }
  let(:container_repository) { create(:container_repository, project: project) }

  subject { described_class.new(user, container_repository) }

  describe 'destroy_container_image' do
    using RSpec::Parameterized::TableSyntax

    let(:tags) { %w[a b c] }

    before do
      stub_container_registry_config(enabled: true)
      stub_container_registry_tags(tags: tags)
    end

    context 'when the project has tag protection rules' do
      before do
        create(
          :container_registry_protection_tag_rule,
          project: project,
          minimum_access_level_for_delete: :owner
        )
      end

      context 'when the container repository has tags' do
        where(:user_role, :expected_result) do
          :owner      | :be_allowed
          :maintainer | :be_disallowed
          :developer  | :be_disallowed
        end

        with_them do
          before do
            project.send(:"add_#{user_role}", user)
          end

          it { is_expected.to send(expected_result, :destroy_container_image) }
        end
      end

      context 'when the container repository does not have tags' do
        let(:tags) { [] }

        [:owner, :maintainer, :developer].each do |user_role|
          context "with the role of #{user_role}" do
            before do
              stub_container_registry_tags(tags: tags)
              project.send(:"add_#{user_role}", user)
            end

            it { expect_allowed(:destroy_container_image) }
          end
        end
      end

      context 'when the current user is an admin' do
        let(:user) { build_stubbed(:admin) }

        before do
          enable_admin_mode!(user)
        end

        it { expect_allowed(:destroy_container_image) }
      end

      context 'when the feature container_registry_protected_tags is disabled' do
        [:owner, :maintainer, :developer].each do |user_role|
          context "with the role of #{user_role}" do
            before do
              stub_feature_flags(container_registry_protected_tags: false)
              project.send(:"add_#{user_role}", user)
            end

            it { expect_allowed(:destroy_container_image) }
          end
        end
      end
    end
  end
end
