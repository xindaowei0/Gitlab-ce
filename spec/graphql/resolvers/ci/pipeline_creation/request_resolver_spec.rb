# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::Ci::PipelineCreation::RequestResolver, feature_category: :continuous_integration do
  include GraphqlHelpers

  let_it_be(:project) { create(:project) }
  let_it_be(:user) { create(:user) }

  context 'when the user can create pipelines in the project' do
    before_all do
      project.add_developer(user)
    end

    it 'returns the request information' do
      expect(::Ci::PipelineCreation::Requests).to receive(:get_request)
        .with(project, 'test-request-id')
        .and_return({ 'id' => 'test-request-id' })

      request = resolve(
        described_class,
        args: { project_path: project.full_path, request_id: 'test-request-id' },
        ctx: { current_user: user }
      )

      expect(request).to eq({ 'id' => 'test-request-id' })
    end
  end

  context 'when the user cannot create pipelines in the project' do
    it 'denies access' do
      request = resolve(
        described_class,
        args: { project_path: project.full_path, request_id: 'test-request-id' },
        ctx: { current_user: user }
      )

      expect(request).to be_an_instance_of(::Gitlab::Graphql::Errors::ResourceNotAvailable)
    end
  end
end
