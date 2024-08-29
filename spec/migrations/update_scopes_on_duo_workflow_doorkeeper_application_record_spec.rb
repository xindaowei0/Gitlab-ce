# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe UpdateScopesOnDuoWorkflowDoorkeeperApplicationRecord, feature_category: :duo_workflow do
  let(:oauth_applications) { table(:oauth_applications) }

  let!(:oauth_application_duo_workflow_ai_scopes) do
    oauth_applications.create!(
      uid: 2,
      secret: 'secret',
      name: 'GitLab Duo Workflow',
      redirect_uri: 'http://reditect.test',
      scopes: 'ai_workflows',
      trusted: true,
      confidential: false
    )
  end

  let!(:oauth_application_duo_workflow_other_scopes) do
    oauth_applications.create!(
      uid: 1,
      secret: 'secret',
      name: 'GitLab Duo Workflow',
      redirect_uri: 'http://reditect.test',
      scopes: 'ai_workflows read_repository',
      trusted: true,
      confidential: false
    )
  end

  let!(:oauth_application_other_application_ai_scopes) do
    oauth_applications.create!(
      uid: 4,
      secret: 'secret',
      name: 'Test',
      redirect_uri: 'http://reditect.test',
      scopes: 'ai_workflows',
      trusted: true,
      confidential: false
    )
  end

  let!(:oauth_application_other_application_other_scopes) do
    oauth_applications.create!(
      uid: 3,
      secret: 'secret',
      name: 'Test',
      redirect_uri: 'http://reditect.test',
      scopes: 'read_repository',
      trusted: true,
      confidential: false
    )
  end

  describe '#up' do
    before do
      allow(Gitlab).to receive(:com?).and_return(true)
    end

    it 'update only the Duo Workflow applications with only ai scopes' do
      expect do
        migrate!
      end.to change { oauth_application_duo_workflow_ai_scopes.reload.scopes }.from('ai_workflows')
      .to('ai_workflows read_repository write_repository').and(
        not_change { oauth_application_duo_workflow_other_scopes.reload.scopes }
      ).and(
        not_change { oauth_application_other_application_ai_scopes.reload.scopes }
      ).and(
        not_change { oauth_application_other_application_other_scopes.reload.scopes }
      )
    end
  end
end
