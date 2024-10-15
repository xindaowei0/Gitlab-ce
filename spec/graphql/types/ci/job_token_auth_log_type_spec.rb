# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GitlabSchema.types['CiJobTokenAuthLog'], feature_category: :continuous_integration do
  specify { expect(described_class.graphql_name).to eq('CiJobTokenAuthLog') }

  it 'has the correct fields' do
    expected_fields = [:path, :last_authorized_at]

    expect(described_class).to have_graphql_fields(*expected_fields)
  end

  describe 'query' do
    let_it_be(:origin_project) { create(:project) }
    let(:scope_field) { subject.dig('data', 'project', 'ciJobTokenAuthLogs') }
    let(:errors_field) { subject['errors'] }
    let(:authorizations_field) { scope_field&.dig('nodes') }
    let(:returned_origin_project_paths) { authorizations_field.pluck('path') }
    let_it_be(:current_project) { create(:project) }

    let(:authorizations_log) do
      create(
        :ci_job_token_authorization,
        origin_project: origin_project,
        access_project: current_project
      )
    end

    let_it_be(:current_user) { create(:user) }

    let(:query) do
      %(
        query {
          project(fullPath: "#{current_project.full_path}") {
            ciJobTokenAuthLogs {
              nodes {
                lastAuthorizedAt
                path
              }
            }
          }
        }
      )
    end

    subject { GitlabSchema.execute(query, context: { current_user: current_user }).as_json }

    context 'without access to authorization logs' do
      before do
        current_project.add_member(current_user, :developer)
      end

      it 'returns no authorizations' do
        expect(authorizations_field).to be_nil
        expect(errors_field.first['message']).to include "don't have permission"
      end
    end

    context 'with access to project' do
      before do
        current_project.add_member(current_user, :maintainer)
      end

      context 'when multiple authorizations in the logs' do
        let_it_be(:origin_project_one) { create(:project) }
        let_it_be(:origin_project_two) { create(:project) }
        let!(:authorization_one) do
          create(:ci_job_token_authorization,
            origin_project: origin_project_one,
            accessed_project: current_project)
        end

        let!(:authorization_two) do
          create(:ci_job_token_authorization,
            origin_project: origin_project_two,
            accessed_project: current_project)
        end

        let(:expected_authorizations_paths) { [origin_project_one.path, origin_project_two.path] }

        it 'returns authorizations logs on current_project' do
          expect(expected_authorizations_paths).to match_array(returned_origin_project_paths)
        end
      end
    end
  end
end
