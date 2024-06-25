# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::Ci::ProjectPipelineAnalyticsResolver, feature_category: :fleet_visibility do
  include GraphqlHelpers

  let_it_be(:public_project) { create(:project, :public) }
  let_it_be(:project) { create(:project, :private) }
  let_it_be(:guest) { create(:user, guest_of: [project, public_project]) }
  let_it_be(:reporter) { create(:user, reporter_of: [project, public_project]) }

  let(:current_user) { reporter }

  specify do
    expect(described_class).to have_nullable_graphql_type(::Types::Ci::AnalyticsType)
  end

  describe '#resolve' do
    def resolve_statistics(project, args)
      ctx = { current_user: current_user }
      resolve(described_class, obj: project, args: args, ctx: ctx)
    end

    subject(:result) { resolve_statistics(project, {}) }

    shared_examples 'returns the pipeline analytics for a given project' do
      let(:expected_keys) do
        [
          :week_pipelines_labels,
          :week_pipelines_totals,
          :week_pipelines_successful,
          :month_pipelines_labels,
          :month_pipelines_totals,
          :month_pipelines_successful,
          :year_pipelines_labels,
          :year_pipelines_totals,
          :year_pipelines_successful,
          :pipeline_times_labels,
          :pipeline_times_values
        ]
      end

      it { expect(result.keys).to match_array(expected_keys) }
    end

    shared_examples 'it returns nils' do
      it { is_expected.to be_nil }
    end

    it_behaves_like 'returns the pipeline analytics for a given project'

    context 'when the user does not have access to the CI/CD analytics data' do
      let(:current_user) { guest }

      it_behaves_like 'it returns nils'
    end

    context 'when the project is public' do
      let(:project) { public_project }

      context 'when public pipelines are disabled' do
        before do
          project.update!(public_builds: false)
        end

        context 'when user is not a member' do
          let(:current_user) { create(:user) }

          it_behaves_like 'it returns nils'
        end

        context 'when user is a guest' do
          let(:current_user) { guest }

          it_behaves_like 'it returns nils'
        end

        context 'when user is a reporter or above' do
          let(:current_user) { reporter }

          it_behaves_like 'returns the pipeline analytics for a given project'
        end
      end

      context 'when public pipelines are enabled' do
        before do
          project.update!(public_builds: true)
        end

        context 'when user is not a member' do
          let(:current_user) { create(:user) }

          it_behaves_like 'returns the pipeline analytics for a given project'
        end
      end
    end
  end
end
