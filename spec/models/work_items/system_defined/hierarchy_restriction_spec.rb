# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::SystemDefined::HierarchyRestriction, feature_category: :team_planning do
  describe 'included modules' do
    subject { described_class }

    it { is_expected.to include(ActiveRecord::FixedItemsModel::Model) }
  end

  describe 'ITEMS configuration' do
    it 'has the correct structure for each item' do
      expect(described_class::ITEMS).to all(
        include(:id, :parent_type_id, :child_type_id, :maximum_depth)
      )
    end

    it 'defines unique IDs' do
      ids = described_class::ITEMS.map { |item| item[:id] } # rubocop:disable Rails/Pluck -- Not an ActiveRecord object
      expect(ids).to eq(ids.uniq)
    end

    it 'references valid work item type IDs' do
      valid_type_ids = [
        described_class::EPIC_ID,
        described_class::ISSUE_ID,
        described_class::TASK_ID,
        described_class::OBJECTIVE_ID,
        described_class::KEY_RESULT_ID,
        described_class::INCIDENT_ID,
        described_class::TICKET_ID
      ]

      described_class::ITEMS.each do |item|
        expect(valid_type_ids).to include(item[:parent_type_id])
        expect(valid_type_ids).to include(item[:child_type_id])
      end
    end

    describe 'defined hierarchies' do
      using RSpec::Parameterized::TableSyntax

      # This tests that the system defined data contains the expected restrictions
      where(:parent_type_sym, :child_type_sym, :should_exist, :max_depth) do
        # Valid combinations that should exist in ITEMS
        :issue      | :task       | true  | 1
        :incident   | :task       | true  | 1
        :epic       | :epic       | true  | 7
        :epic       | :issue      | true  | 1
        :objective  | :objective  | true  | 9
        :objective  | :key_result | true  | 1
        :ticket     | :task       | true  | 1

        # Invalid combinations that should NOT exist in ITEMS
        :task       | :issue      | false | nil
        :issue      | :issue      | false | nil
        :key_result | :objective  | false | nil
        :key_result | :key_result | false | nil
        :objective  | :issue      | false | nil
        :task       | :objective  | false | nil
        :task       | :task       | false | nil
      end

      with_them do
        it 'correctly defines hierarchy restrictions' do
          parent_id = described_class.const_get("#{parent_type_sym.upcase}_ID", false)
          child_id = described_class.const_get("#{child_type_sym.upcase}_ID", false)

          item = described_class.find_by(parent_type_id: parent_id, child_type_id: child_id)

          if should_exist
            expect(item).not_to be_nil, "Expected #{parent_type_sym}->#{child_type_sym} to be defined"
            expect(item.maximum_depth).to eq(max_depth) if max_depth
          else
            expect(item).to be_nil, "Expected #{parent_type_sym}->#{child_type_sym} NOT to be defined"
          end
        end
      end
    end
  end

  describe 'usage by ParentLink' do
    it 'can be queried by parent and child type IDs' do
      restriction = described_class.find_by(
        parent_type_id: described_class::EPIC_ID,
        child_type_id: described_class::ISSUE_ID
      )

      expect(restriction).not_to be_nil
      expect(restriction.maximum_depth).to eq(1)
    end
  end
end
