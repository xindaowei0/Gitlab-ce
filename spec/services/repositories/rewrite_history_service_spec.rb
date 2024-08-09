# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Repositories::RewriteHistoryService, feature_category: :source_code_management do
  subject(:service) { described_class.new(project, user) }

  let_it_be_with_reload(:project) { create(:project, :repository) }
  let_it_be(:user) { create(:user, owner_of: project) }

  describe '#execute', :aggregate_failures do
    subject(:execute) { service.execute(blob_oids: blob_oids) }

    let_it_be(:blob_to_remove) { project.repository.blob_at('master', 'README.md') }
    let(:blob_oids) { [blob_to_remove.id] }

    it 'removes the provided blob' do
      is_expected.to be_success

      expect(project.repository.blob_at('master', 'README.md')).to be_nil
    end

    context 'when user does not have permissions' do
      let(:user) { create(:user, maintainer_of: project) }

      it 'returns an error' do
        is_expected.to be_error
        expect(execute.message).to eq('Access Denied')
      end
    end

    context 'when blob_oids are not set' do
      let(:blob_oids) { [] }

      it 'returns an error' do
        is_expected.to be_error
        expect(execute.message).to eq('blob_oids are not set')
      end
    end

    context 'when provided blob is invalid' do
      let(:blob_oids) { ['wrong'] }

      it 'returns an error' do
        is_expected.to be_error
        expect(execute.message).to include('invalid object ID')
      end
    end

    context 'when repostory is already read only' do
      before do
        project.set_repository_read_only!
      end

      it 'returns an error' do
        is_expected.to be_error
        expect(execute.message).to eq('Repository already read-only')
      end
    end
  end
end
