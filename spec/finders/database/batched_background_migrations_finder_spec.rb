# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Database::BatchedBackgroundMigrationsFinder do
  let!(:migration_1) { create(:batched_background_migration, created_at: Time.now - 2) }
  let!(:migration_2) { create(:batched_background_migration, created_at: Time.now - 1) }
  let!(:migration_3) { create(:batched_background_migration, created_at: Time.now - 3) }

  let(:params) { {} }

  let(:finder) { described_class.new(params: params) }

  describe '#execute' do
    subject(:execute) { finder.execute }

    it 'returns migrations order by created_at (DESC)' do
      is_expected.to eq([migration_2, migration_1, migration_3])
    end

    it 'limits the number of returned migrations' do
      stub_const('Database::BatchedBackgroundMigrationsFinder::RETURNED_MIGRATIONS', 2)

      is_expected.to eq([migration_2, migration_1])
    end

    context 'when database is specified' do
      using RSpec::Parameterized::TableSyntax

      where(:database, :base_model) do
        'main'      | ActiveRecord::Base
        'ci'        | Ci::ApplicationRecord
      end

      let(:params) { { database: database } }

      with_them do
        it 'uses correct connection' do
          expect(base_model).to receive(:connection).at_least(:once).and_call_original

          execute
        end
      end
    end

    describe 'filtering by job class' do
      let!(:my_migration) { create(:batched_background_migration, job_class_name: "MyJob") }

      let(:params) { { job_class_name: "MyJob" } }

      it 'returns filtered results' do
        is_expected.to eq([my_migration])
      end
    end
  end
end
