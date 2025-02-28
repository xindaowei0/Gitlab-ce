# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillIncidentManagementPendingIssueEscalationsNamespaceId,
  feature_category: :incident_management,
  schema: 20250228142819 do
  include_examples 'desired sharding key backfill job' do
    let(:batch_table) { :incident_management_pending_issue_escalations }
    let(:backfill_column) { :namespace_id }
    let(:backfill_via_table) { :issues }
    let(:backfill_via_column) { :namespace_id }
    let(:backfill_via_foreign_key) { :issue_id }
  end
end
