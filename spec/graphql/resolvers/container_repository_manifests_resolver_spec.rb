# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::ContainerRepositoryManifestsResolver, feature_category: :container_registry do
  include GraphqlHelpers

  let(:manifest_content) do
    Gitlab::Json.parse(File.read(Rails.root.join(*%w[spec fixtures container_registry tag_manifest.json])))
  end

  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project, :public) }
  let_it_be_with_reload(:repository) { create(:container_repository, project: project) }

  describe '#resolve' do
    subject(:manifest) { resolve(described_class, args: args, ctx: { current_user: user }) }

    before do
      stub_container_registry_config(enabled: true)
    end

    context 'with existing manifest' do
      let(:args) { { repository_id: repository.to_global_id.to_s, reference: 'latest' } }

      before do
        allow_next_instance_of(ContainerRegistry::Client) do |client|
          allow(client).to receive(:repository_manifest)
            .with(repository.path, 'latest')
            .and_return(manifest_content)
        end
      end

      it 'sets payload data' do
        expect(manifest).to be_instance_of(::ContainerRegistry::Manifest)
        expect(manifest.payload).to eq(manifest_content)
      end
    end

    context 'with nonexistent manifest' do
      let(:args) { { repository_id: repository.to_global_id.to_s, reference: 'nonexistent' } }

      before do
        allow_next_instance_of(ContainerRegistry::Client) do |client|
          allow(client).to receive(:repository_manifest)
            .with(repository.path, 'nonexistent')
            .and_return(nil)
        end
      end

      it 'returns nil' do
        expect(manifest).to be_instance_of(::ContainerRegistry::Manifest)
        expect(manifest.payload).to be_nil
      end
    end
  end
end
