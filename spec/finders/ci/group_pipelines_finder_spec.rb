# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::GroupPipelinesFinder, feature_category: :continuous_integration do
  let_it_be(:group) { create(:group) }
  let_it_be(:subgroup) { create(:group, parent: group) }
  let_it_be(:project1) { create(:project, :public, :repository, namespace: group) }
  let_it_be(:project2) { create(:project, :public, :repository, namespace: group) }
  let_it_be(:subgroup_project) { create(:project, :public, :repository, namespace: subgroup) }
  let_it_be(:external_project) { create(:project, :public, :repository) }

  let(:current_user) { nil }
  let(:params) { {} }

  subject(:execute) { described_class.new(group, current_user, params).execute }

  describe '#execute' do
    context 'when params is empty' do
      let(:params) { {} }
      let!(:pipeline1) { create(:ci_pipeline, project: project1) }
      let!(:pipeline2) { create(:ci_pipeline, project: project2) }
      let!(:subgroup_pipeline) { create(:ci_pipeline, project: subgroup_project) }
      let!(:external_pipeline) { create(:ci_pipeline, project: external_project) }

      it 'returns pipelines from group projects only' do
        is_expected.to match_array([pipeline1, pipeline2])
      end

      it 'does not include pipelines from subgroups by default' do
        is_expected.not_to include(subgroup_pipeline)
      end

      it 'does not include pipelines from external projects' do
        is_expected.not_to include(external_pipeline)
      end
    end

    context 'when include_subgroups is true' do
      let(:params) { { include_subgroups: true } }
      let!(:pipeline1) { create(:ci_pipeline, project: project1) }
      let!(:pipeline2) { create(:ci_pipeline, project: project2) }
      let!(:subgroup_pipeline) { create(:ci_pipeline, project: subgroup_project) }
      let!(:external_pipeline) { create(:ci_pipeline, project: external_project) }

      it 'returns pipelines from group and subgroup projects' do
        is_expected.to match_array([pipeline1, pipeline2, subgroup_pipeline])
      end

      it 'does not include pipelines from external projects' do
        is_expected.not_to include(external_pipeline)
      end
    end

    context 'when group has child pipelines' do
      let!(:parent_pipeline) { create(:ci_pipeline, project: project1) }
      let!(:child_pipeline) { create(:ci_pipeline, project: project1, source: :parent_pipeline) }

      let!(:pipeline_source) do
        create(:ci_sources_pipeline, pipeline: child_pipeline, source_pipeline: parent_pipeline)
      end

      it 'filters out child pipelines and shows only the parents by default' do
        is_expected.to eq([parent_pipeline])
      end

      context 'when source is parent_pipeline' do
        let(:params) { { source: 'parent_pipeline' } }

        it 'does not filter out child pipelines' do
          is_expected.to eq([child_pipeline])
        end
      end
    end

    context 'when source is specified' do
      let(:params) { { source: 'web' } }
      let!(:web_pipeline) { create(:ci_pipeline, project: project1, source: 'web') }
      let!(:push_pipeline) { create(:ci_pipeline, project: project2, source: 'push') }
      let!(:api_pipeline) { create(:ci_pipeline, project: project1, source: 'api') }

      it 'returns only the matched pipeline' do
        is_expected.to eq([web_pipeline])
      end
    end

    context 'when the group has projects with limited access' do
      let_it_be(:private_project) { create(:project, :private, :repository, namespace: group) }
      let_it_be(:current_user) { create(:user) }
      let!(:public_pipeline) { create(:ci_pipeline, project: project1) }
      let!(:private_pipeline) { create(:ci_pipeline, project: private_project) }

      context 'when the user has access to the private project' do
        before_all do
          private_project.add_developer(current_user)
        end

        it 'returns pipelines from both projects' do
          is_expected.to contain_exactly(public_pipeline, private_pipeline)
        end
      end

      context 'when the user does not have access to the private project' do
        it 'returns only pipelines from public projects' do
          is_expected.to contain_exactly(public_pipeline)
        end
      end
    end

    describe 'ordering' do
      using RSpec::Parameterized::TableSyntax

      let(:params) { { order_by: order_by, sort: sort } }

      let!(:pipeline_1) do
        create(:ci_pipeline, :scheduled, project: project1, iid: 11, ref: 'master',
          created_at: Time.now, updated_at: Time.now, user: create(:user))
      end

      let!(:pipeline_2) do
        create(:ci_pipeline, :created, project: project2, iid: 12, ref: 'feature',
          created_at: 1.day.ago, updated_at: 2.hours.ago, user: create(:user))
      end

      let!(:pipeline_3) do
        create(:ci_pipeline, :success, project: project1, iid: 8, ref: 'patch',
          created_at: 2.days.ago, updated_at: 1.hour.ago, user: create(:user))
      end

      where(:order_by, :sort, :ordered_pipelines) do
        'id'         | 'asc'  | [:pipeline_1, :pipeline_2, :pipeline_3]
        'id'         | 'desc' | [:pipeline_3, :pipeline_2, :pipeline_1]
        'ref'        | 'asc'  | [:pipeline_2, :pipeline_1, :pipeline_3]
        'ref'        | 'desc' | [:pipeline_3, :pipeline_1, :pipeline_2]
        'status'     | 'asc'  | [:pipeline_2, :pipeline_1, :pipeline_3]
        'status'     | 'desc' | [:pipeline_3, :pipeline_1, :pipeline_2]
        'updated_at' | 'asc'  | [:pipeline_2, :pipeline_3, :pipeline_1]
        'updated_at' | 'desc' | [:pipeline_1, :pipeline_3, :pipeline_2]
        'created_at' | 'asc'  | [:pipeline_3, :pipeline_2, :pipeline_1]
        'created_at' | 'desc' | [:pipeline_1, :pipeline_2, :pipeline_3]
        'user_id'    | 'asc'  | [:pipeline_1, :pipeline_2, :pipeline_3]
        'user_id'    | 'desc' | [:pipeline_3, :pipeline_2, :pipeline_1]
        'invalid'    | 'asc'  | [:pipeline_1, :pipeline_2, :pipeline_3]
        'id'         | 'err'  | [:pipeline_3, :pipeline_2, :pipeline_1]
      end

      with_them do
        it 'returns the pipelines ordered' do
          expect(execute).to eq(ordered_pipelines.map { |name| public_send(name) })
        end
      end
    end

    context 'when group is nil' do
      let(:group) { nil }

      it 'returns none' do
        is_expected.to eq(Ci::Pipeline.none)
      end
    end
  end
end
