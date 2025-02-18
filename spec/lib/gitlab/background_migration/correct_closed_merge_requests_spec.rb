# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::CorrectClosedMergeRequests, feature_category: :code_review_workflow do
  let(:projects) { table(:projects) }
  let(:namespaces) { table(:namespaces) }
  let(:organizations) { table(:organizations) }

  let(:user) { table(:users).create!(name: 'user1', email: 'user1@example.com', projects_limit: 5) }

  let(:organization) { organizations.create!(name: 'organization', path: 'organization') }
  let(:namespace) { namespaces.create!(name: 'name', path: 'path', organization_id: organization.id) }

  let(:project) do
    projects.create!(
      name: "project",
      path: "project",
      namespace_id: namespace.id,
      project_namespace_id: namespace.id,
      organization_id: organization.id
    )
  end

  let(:opened) { MergeRequest.available_states[:opened] }
  let(:merged) { MergeRequest.available_states[:merged] }
  let(:closed) { MergeRequest.available_states[:closed] }

  let(:mr_defaults) { { target_project_id: project.id, target_branch: "main" } }

  let!(:merge_request_1) { table(:merge_requests).create!({ source_branch: "m1", state_id: closed, **mr_defaults }) }
  let!(:merge_request_2) { table(:merge_requests).create!({ source_branch: "m2", state_id: merged, **mr_defaults }) }
  let!(:merge_request_3) { table(:merge_requests).create!({ source_branch: "m3", state_id: closed, **mr_defaults }) }
  let!(:merge_request_4) { table(:merge_requests).create!({ source_branch: "m4", state_id: merged, **mr_defaults }) }
  let!(:merge_request_5) { table(:merge_requests).create!({ source_branch: "m5", state_id: merged, **mr_defaults }) }
  let!(:merge_request_6) { table(:merge_requests).create!({ source_branch: "m6", state_id: opened, **mr_defaults }) }

  let!(:merge_request_metric_1) do
    table(:merge_request_metrics).create!({
      merge_request_id: merge_request_1.id,
      target_project_id: project.id,
      merged_by_id: user.id,
      merged_at: DateTime.yesterday
    })
  end

  let(:migration) do
    described_class.new(
      start_id: merge_request_1.id,
      end_id: merge_request_6.id,
      batch_table: :merge_requests,
      batch_column: :id,
      sub_batch_size: 10,
      pause_ms: 0,
      connection: ApplicationRecord.connection
    )
  end

  subject(:perform_migration) do
    migration.perform
  end

  it "fixes the merge requests" do
    perform_migration

    expect(merge_request_1.reload.state_id).to be(merged)
  end
end
