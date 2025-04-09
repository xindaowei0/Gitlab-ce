# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Project Pages Domains query', feature_category: :pages do
  include GraphqlHelpers

  let_it_be(:project_maintainer) { create(:user) }
  let_it_be(:project_developer) { create(:user) }
  let_it_be(:project) { create(:project, maintainers: project_maintainer, developers: project_developer) }
  let_it_be(:pages_domains) do
    [
      create(:pages_domain, project: project)
    ]
  end

  let(:query) do
    <<~GRAPHQL
      query GetProjectWithPagesDomains {
        project(fullPath: "#{project.full_path}") {
          pagesDomains {
              #{all_graphql_fields_for('PagesDomain', max_depth: 1)}
            }
          }
        }
    GRAPHQL
  end

  before do
    post_graphql(query, current_user: current_user)
  end

  describe 'user is authorized' do
    let(:current_user) { project_maintainer }
    let(:expected_domain) { pages_domains[0] }

    describe 'response' do
      it 'returns a domain with all of the expected fields' do
        post_graphql(query, current_user: current_user)
        expect(graphql_data_at(:project, :pages_domains)).to contain_exactly(
          {
            'id' => global_id_of(expected_domain),
            'domain' => expected_domain.domain,
            'certificate' => expected_domain.certificate,
            'certificateSource' => expected_domain.certificate_source&.upcase,
            'certificateValidNotAfter' => expected_domain.certificate_valid_not_after&.iso8601,
            'certificateValidNotBefore' => expected_domain.certificate_valid_not_before&.iso8601,
            'enabledUntil' => expected_domain.enabled_until&.iso8601,
            'verifiedAt' => expected_domain.verified_at&.iso8601,
            'autoSslEnabled' => expected_domain.auto_ssl_enabled,
            'autoSslFailed' => expected_domain.auto_ssl_failed,
            'removeAt' => expected_domain.remove_at&.iso8601,
            'wildcard' => expected_domain.wildcard
          }
        )
      end
    end
  end
end
