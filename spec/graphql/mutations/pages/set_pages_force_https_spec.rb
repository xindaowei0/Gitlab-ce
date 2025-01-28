# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::Pages::SetPagesForceHttps, feature_category: :pages do
  include GraphqlHelpers

  let_it_be(:project) { create(:project, :public) }
  let_it_be(:developer) { create(:user, developer_of: project) }
  let_it_be(:owner) { create(:user, owner_of: project) }

  let(:mutation) { described_class.new(object: nil, context: query_context, field: nil) }
  let(:project_gid) { project.to_global_id }
  let(:mutation_arguments) do
    {
      id: project_gid,
      value: true
    }
  end

  describe '#resolve' do
    subject(:resolve) { mutation.resolve(**mutation_arguments) }

    context 'when the current user has owner access to the project' do
      let(:current_user) { owner }

      # Debug the project_gid value
      before do
        puts "Project GID: #{project_gid}"
        puts "Project ID: #{project.id}"
        puts "owner permissions: #{owner.can?(:admin_project, project)}"
      end

      it 'calls set_pages_force_https on the project' do
        expect(project).to receive(:set_pages_force_https).with(true)
        resolve
      end

      it 'returns the project' do
        expect(resolve[:project]).to eq(project)
      end

      it 'returns no errors' do
        expect(resolve[:errors]).to be_empty
      end

      context 'when setting force https to false' do
        let(:mutation_arguments) do
          {
            id: project_gid,
            value: false
          }
        end

        it 'calls set_pages_force_https with false' do
          expect_next_instance_of(::Project) do |project|
            expect(project).to receive(:set_pages_force_https).with(false)
          end

          resolve
        end
      end
    end

    context 'when the current user does not have owner access' do
      let(:current_user) { developer }

      it 'raises an error' do
        expect { resolve }.to raise_error(
          Gitlab::Graphql::Errors::ResourceNotAvailable,
          Gitlab::Graphql::Authorize::AuthorizeResource::RESOURCE_ACCESS_ERROR
        )
      end
    end

    context 'when the project does not exist' do
      let(:current_user) { owner }
      let(:project_gid) { global_id_of(create(:project)) }

      it 'raises an error' do
        expect { resolve }.to raise_error(
          Gitlab::Graphql::Errors::ResourceNotAvailable
        )
      end
    end
  end
end
