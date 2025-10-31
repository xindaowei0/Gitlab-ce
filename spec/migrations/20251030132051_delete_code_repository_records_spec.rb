# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe DeleteCodeRepositoryRecords, migration: :gitlab_main, feature_category: :global_search do
  let(:code_repositories) { table(:p_ai_active_context_code_repositories) }
  let(:organization) { table(:organizations).create!(name: 'organization', path: 'organization') }
  let(:namespace) { table(:namespaces).create!(name: 'namespace', path: 'namespace', organization_id: organization.id) }
  let(:project) do
    table(:projects).create!(
      namespace_id: namespace.id,
      project_namespace_id: namespace.id,
      organization_id: organization.id
    )
  end

  before do
    code_repositories.create!(project_id: project.id, metadata: {})
    code_repositories.create!(project_id: project.id, metadata: {})
  end

  describe '#up' do
    context 'when on GitLab.com (except JH)' do
      before do
        allow(Gitlab).to receive(:com_except_jh?).and_return(true)
      end

      it 'deletes all code repository records' do
        expect { migrate! }.to change { code_repositories.count }.from(2).to(0)
      end
    end

    context 'when not on GitLab.com (except JH)' do
      before do
        allow(Gitlab).to receive(:com_except_jh?).and_return(false)
      end

      it 'does not delete any records' do
        expect { migrate! }.not_to change { code_repositories.count }
      end
    end
  end
end
