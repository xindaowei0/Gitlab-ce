# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Import::PlaceholderUserAttribute, type: :model, feature_category: :importers do
  describe 'associations' do
    it 'belong to placeholder_user' do
      is_expected.to belong_to(:placeholder_user).class_name('User').inverse_of(:import_placeholder_user_attribute)
    end
  end

  describe 'validations' do
    it { is_expected.to validate_numericality_of(:deletion_attempts).is_greater_than_or_equal_to(0) }
    it { is_expected.to validate_inclusion_of(:marked_for_deletion).in_array([true, false]) }
  end

  describe 'scopes' do
    describe '.marked_for_deletion' do
      let!(:marked_attribute) { create(:import_placeholder_user_attribute, marked_for_deletion: true) }
      let!(:unmarked_attribute) { create(:import_placeholder_user_attribute, marked_for_deletion: false) }

      it 'returns only records marked for deletion' do
        expect(described_class.marked_for_deletion).to include(marked_attribute)
        expect(described_class.marked_for_deletion).not_to include(unmarked_attribute)
      end
    end
  end

  describe 'table name' do
    it 'uses the correct table name' do
      expect(described_class.table_name).to eq('import_placeholder_user_attributes')
    end
  end
end
