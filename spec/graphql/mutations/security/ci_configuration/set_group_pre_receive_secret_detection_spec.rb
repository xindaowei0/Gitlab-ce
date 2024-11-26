# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::Security::CiConfiguration::SetGroupPreReceiveSecretDetection, feature_category: :security_policy_management do
  include GraphqlHelpers

  let_it_be(:project) { create(:project, :public, :repository) }
  let_it_be(:current_user) { create(:user) }
  let_it_be(:group) { create(:group) }
  let_it_be(:project1) { create(:project, :public, :repository, group: group) }
  let_it_be(:project2) { create(:project, :public, :repository, group: group) }

  subject { described_class.new(object: nil, context: { current_user: current_user }, field: nil) }

  before_all do
    group.add_owner(current_user)
  end

  describe '#resolve' do
    let(:projects_to_exclude) { [] }
    let(:enable) { true }
    let(:mutation_params) do
      {
        enable: enable,
        group_id: group.to_global_id,
        projects_to_exclude: projects_to_exclude
      }
    end

    shared_examples 'raises an error' do |error_message|
      it 'raises the expected error' do
        expect do
          mutation.resolve(**mutation_params)
        end.to raise_error(Gitlab::Graphql::Errors::ResourceNotAvailable, error_message)
      end
    end

    context 'when user has permission' do
      it 'enables the group pre-receive secret detection setting' do
        expect { mutation.resolve(**mutation_params) }.to change {
          group.security_setting.pre_receive_secret_detection_enabled
        }.to(true)
      end

      context 'when disabling the setting' do
        let(:enable) { false }

        it 'disables the group pre-receive secret detection setting' do
          group.security_setting.update!(pre_receive_secret_detection_enabled: true)

          expect { mutation.resolve(**mutation_params) }.to change {
            group.security_setting.pre_receive_secret_detection_enabled
          }.to(false)
        end
      end

      context 'with excluded projects' do
        let(:projects_to_exclude) { [project1.to_global_id.to_s, project2.to_global_id.to_s] }

        it 'updates the excluded projects list' do
          expect { mutation.resolve(**mutation_params) }.to change {
            group.security_setting.reload.pre_receive_secret_detection_excluded_projects
          }.to([project1.id, project2.id])
        end
      end
    end

    context 'when user lacks permission' do
      before_all do
        group.add_reporter(current_user)
      end

      it_behaves_like 'raises an error', 'You are not authorized to perform this action'
    end
  end
end
