# frozen_string_literal: true

require 'spec_helper'

RSpec.describe UniquenessWithTrimValidator, feature_category: :shared do
  before_all do
    ApplicationRecord.connection.execute(
      <<~SQL
        CREATE TABLE IF NOT EXISTS _test_unique_trim (
          id smallint PRIMARY KEY,
          name VARCHAR(500)
        );
      SQL
    )
  end

  let_it_be(:test_model) do
    Class.new(ApplicationRecord) do
      self.table_name = :_test_unique_trim

      def self.name
        'TestUniqueTrim'
      end

      validates :name, uniqueness_with_trim: true
    end
  end

  let(:existing_record_name) { 'Some Name' }

  subject { test_model.new(name: new_record_name) }

  before do
    test_model.create!(id: 1, name: existing_record_name)
  end

  it 'uses TRIM(BOTH FROM lower()) to validate' do
    new_record = test_model.new(name: 'test')

    expect do
      new_record.valid?
    end.to make_queries_matching(/TRIM\(BOTH FROM lower\(_test_unique_trim.name\)\) = TRIM\(BOTH FROM lower\('test'/)
  end

  it 'adds an error to the record' do
    new_record = test_model.new(name: existing_record_name)

    new_record.valid?

    expect(new_record.errors.full_messages).to include('Name has already been taken')
  end

  context 'when new record has leading whitespace' do
    let(:new_record_name) { " #{existing_record_name}" }

    it { is_expected.to be_invalid }
  end

  context 'when new record has trailing whitespace' do
    let(:new_record_name) { "#{existing_record_name} " }

    it { is_expected.to be_invalid }
  end

  context 'when new record does not match casing' do
    let(:new_record_name) { existing_record_name.upcase }

    it { is_expected.to be_invalid }
  end

  context 'when new record name does not match' do
    let(:new_record_name) { "#{existing_record_name} something else" }

    it { is_expected.to be_valid }
  end

  context 'when updating a record' do
    let(:existing_record) { test_model.first }

    subject(:updated) { existing_record.update(name: new_name) } # rubocop:disable Rails/SaveBang -- Checking the return value in specs

    context 'when new value is exactly the same' do
      let(:new_name) { existing_record_name }

      it { is_expected.to be_truthy }
    end

    context 'when new value is the same in a different casing' do
      let(:new_name) { existing_record_name.upcase }

      it { is_expected.to be_truthy }

      it 'does update the record to the new casing' do
        expect do
          updated
        end.to change { existing_record.reload.name }.from(existing_record_name).to(existing_record_name.upcase)
      end
    end
  end
end
