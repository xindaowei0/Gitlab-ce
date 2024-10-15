# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::Ci::JobTokenAuthLogsResolver, feature_category: :continuous_integration do
  include GraphqlHelpers

  let_it_be(:current_user) { create(:user) }
  let_it_be(:current_project) { create(:project) }

  specify do
    expect(described_class).to have_nullable_graphql_type(::Types::Ci::JobTokenAuthLogType)
  end

  subject(:resolver_scope) { resolve(described_class, ctx: { current_user: current_user }, obj: current_project) }

  describe '#resolve' do
    context 'with access to scope' do
      before do
        current_project.add_member(current_user, :maintainer)
      end

      it 'returns an empty logs list' do
        expect(resolver_scope).to eq([])
      end

      context 'when accessed projects are in the logs' do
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

        it 'resolves projects' do
          expect(resolver_scope).to contain_exactly(authorization_one, authorization_two)
        end
      end
    end

    context 'without access to scope' do
      it 'generates an error' do
        expect_graphql_error_to_be_created(Gitlab::Graphql::Errors::ResourceNotAvailable) { resolver_scope }
      end
    end
  end
end
