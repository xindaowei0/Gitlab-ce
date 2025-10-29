# frozen_string_literal: true

# Requires these let variables to be set by the caller:
# - note
# - record_attrs
RSpec.shared_examples 'model with associated note' do
  describe 'associations' do
    it { is_expected.to belong_to(:namespace) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:namespace).on(:create) }
  end

  describe 'callbacks' do
    describe '#ensure_namespace_id' do
      it 'sets the namespace id from the note namespace id' do
        new_record = described_class.create!(record_attrs)

        expect(new_record.namespace_id).not_to be_nil
        expect(new_record.namespace_id).to eq(note.namespace_id)
      end
    end
  end
end
