# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe UpdateRegexpUsesRe2ToTrue, :migration, feature_category: :source_code_management do
  let(:migration) { described_class.new }
  let(:push_rules) { table(:push_rules) }

  before do
    # Create test records with different regexp_uses_re2 values
    push_rules.create!(regexp_uses_re2: false, commit_message_regex: '.*')
    push_rules.create!(regexp_uses_re2: false, commit_message_regex: 'test.*')
    push_rules.create!(regexp_uses_re2: true, commit_message_regex: 'already-true.*')
  end

  describe '#up' do
    it 'updates regexp_uses_re2 from false to true' do
      # Count records before migration
      false_count_before = push_rules.where(regexp_uses_re2: false).count
      true_count_before = push_rules.where(regexp_uses_re2: true).count

      expect(false_count_before).to eq(2)
      expect(true_count_before).to eq(1)

      # Run migration
      migration.up

      # Verify all records now have regexp_uses_re2 set to true
      expect(push_rules.where(regexp_uses_re2: false).count).to eq(0)
      expect(push_rules.where(regexp_uses_re2: true).count).to eq(3)
    end

    it 'handles empty tables gracefully' do
      # Clear the table
      push_rules.delete_all

      # Run migration - should not raise errors
      expect { migration.up }.not_to raise_error
    end

    it 'processes records in batches' do
      # Create more records to test batching
      10.times { push_rules.create!(regexp_uses_re2: false, commit_message_regex: 'batch-test.*') }

      # Spy on the batching method to verify it's used with correct batch size
      expect(migration).to receive(:update_column_in_batches)
                             .with(:push_rules, :regexp_uses_re2, true, batch_size: described_class::BATCH_SIZE)
                             .and_call_original

      migration.up

      # Verify all records were updated
      expect(push_rules.where(regexp_uses_re2: false).count).to eq(0)
    end
  end

  describe '#down' do
    it 'is a no-op' do
      # Record the state before
      records_before = push_rules.pluck(:id, :regexp_uses_re2)

      # Run the down migration
      migration.down

      # Verify nothing changed
      records_after = push_rules.pluck(:id, :regexp_uses_re2)
      expect(records_after).to match_array(records_before)
    end
  end
end
