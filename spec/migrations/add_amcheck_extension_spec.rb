# frozen_string_literal: true

require 'spec_helper'

RSpec.describe AddAmcheckExtension, feature_category: :database do
  let(:migration) { described_class.new }

  before do
    # Suppress actual stdout/stderr output during tests
    allow(migration).to receive(:warn)
    allow(migration).to receive(:say)
  end

  describe '#up' do
    it 'calls create_extension with amcheck' do
      expect(migration).to receive(:create_extension).with('amcheck')

      migration.up
    end

    context 'when create_extension raises an error' do
      it 'rescues the error and continues the migration' do
        expect(migration).to receive(:create_extension)
          .with('amcheck')
          .and_raise(ActiveRecord::StatementInvalid, 'permission denied')
          .at_least(1)

        expect { migration.up }.not_to raise_error

        expect(migration.up).to be(true)
      end
    end
  end

  describe '#down' do
    it 'calls drop_extension with amcheck' do
      expect(migration).to receive(:drop_extension).with('amcheck')

      migration.down
    end

    context 'when drop_extension raises an error' do
      it 'rescues the error and continues the migration' do
        expect(migration).to receive(:drop_extension)
          .with('amcheck')
          .and_raise(ActiveRecord::StatementInvalid, 'permission denied')
          .at_least(1)

        expect { migration.down }.not_to raise_error

        expect(migration.down).to be(true)
      end
    end
  end
end
