# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::JobToken::ClearAutopopulatedAllowlistService, feature_category: :secrets_management do
  let_it_be(:accessed_project) { create(:project) }

  let(:service) { described_class.new(accessed_project.id) }

  describe '#execute' do
    it 'deletes autopopulated group scope links' do
      create(:ci_job_token_group_scope_link, source_project: accessed_project, autopopulated: true)
      create(:ci_job_token_group_scope_link, source_project: accessed_project, autopopulated: false)

      expect { service.execute }.to change { Ci::JobToken::GroupScopeLink.count }.by(-1)
    end

    it 'deletes autopopulated project scope links' do
      create(:ci_job_token_project_scope_link, source_project: accessed_project, autopopulated: true)
      create(:ci_job_token_project_scope_link, source_project: accessed_project, autopopulated: false)

      expect { service.execute }.to change { Ci::JobToken::ProjectScopeLink.count }.by(-1)
    end

    it 'does not delete non-autopopulated links' do
      create(:ci_job_token_group_scope_link, source_project: accessed_project, autopopulated: false)
      create(:ci_job_token_project_scope_link, source_project: accessed_project, autopopulated: false)

      expect { service.execute }.not_to change { Ci::JobToken::GroupScopeLink.count }
      expect { service.execute }.not_to change { Ci::JobToken::ProjectScopeLink.count }
    end

    it 'executes within a transaction' do
      expect(ApplicationRecord).to receive(:transaction).and_yield

      service.execute
    end

    it 'only deletes links for the given project' do
      create(:ci_job_token_group_scope_link, source_project: accessed_project, autopopulated: true)
      create(:ci_job_token_group_scope_link, source_project: create(:project), autopopulated: true)
      create(:ci_job_token_project_scope_link, source_project: accessed_project, autopopulated: true)
      create(:ci_job_token_project_scope_link, source_project: create(:project), autopopulated: true)

      expect do
        service.execute
      end.to change { Ci::JobToken::GroupScopeLink.count }.by(-1)
        .and change { Ci::JobToken::ProjectScopeLink.count }.by(-1)
    end
  end
end
