# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::Branches::Delete, feature_category: :source_code_management do
  include GraphqlHelpers

  let_it_be(:project) { create(:project, :public, :repository) }
  let_it_be(:current_user) { create(:user) }

  subject(:mutation) { described_class.new(object: nil, context: query_context, field: nil) }

  describe '#resolve' do
    subject(:resolve) { mutation.resolve(project_path: project_path, name: branch) }

    let(:project_path) { project.full_path }

    let(:branch) { 'branch' }

    it 'raises an error if the resource is not accessible to the user' do
      expect { resolve }.to raise_error(Gitlab::Graphql::Errors::ResourceNotAvailable)
    end

    context 'when the user can delete a branch' do
      before_all do
        project.add_developer(current_user)
      end

      before do
        allow_next_instance_of(::Branches::DeleteService, project, current_user) do |delete_service|
          allow(delete_service).to receive(:execute).with(branch) { service_result }
        end
      end

      context 'when project path is incorrect' do
        let(:project_path) { 'unknown' }

        it 'raises an error if the resource is not accessible to the user' do
          expect { resolve }.to raise_error(Gitlab::Graphql::Errors::ResourceNotAvailable)
        end
      end

      context 'when service successfully deletes a branch' do
        let(:service_result) { ServiceResponse.success }

        it 'returns a result' do
          expect(resolve[:errors]).to be_empty
          expect(resolve[:branch]).to be_nil
        end
      end

      context 'when service fails to delete a branch' do
        let(:service_result) { ServiceResponse.error(message: 'No such branch') }

        it 'returns an error' do
          expect(resolve[:errors]).to eq(['No such branch'])
          expect(resolve[:branch]).to be_nil
        end
      end
    end
  end
end
