# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillSpamLogsOrganizationId, feature_category: :instance_resiliency do
  include_examples 'desired sharding key backfill job' do
    let(:batch_table) { :spam_logs }
    let(:backfill_column) { :organization_id }
    let(:backfill_via_table) { :users }
    let(:backfill_via_column) { :organization_id }
    let(:backfill_via_foreign_key) { :user_id }
  end
end
