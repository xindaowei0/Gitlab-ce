# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::CleanupBuildNameWorker, feature_category: :continuous_integration do
  let_it_be(:very_old_build) { create(:ci_build, :failed, :with_build_name, created_at: 1.year.ago) }
  let_it_be(:slightly_old_build) { create(:ci_build, :success, :with_build_name, created_at: 4.months.ago) }
  let_it_be(:build_exactly_3_months_ago) { create(:ci_build, :success, :with_build_name, created_at: 3.months.ago - 1.day) }
  let_it_be(:new_build) { create(:ci_build, :with_build_name, created_at: 1.day.ago) }

  describe '#perform' do
    subject(:worker) { described_class.new }

    it 'deleted build name records older than 3 months' do
      expect(Ci::Build.count).to eq(4)
      expect(Ci::BuildName.count).to eq(4)

      worker.perform

      expect(Ci::Build.count).to eq(4)
      expect(Ci::BuildName.ids).to match_array([new_build.id])
    end

    context 'with no records found' do
      before do
        stub_const("#{described_class}::CUT_OFF_DATE", 2.years.ago)
      end

      it 'returns if there are no records to be deleted' do
        worker.perform

        expect(Ci::Build.count).to eq(4)
        expect(Ci::BuildName.count).to eq(4)
      end
    end

    context 'with batches' do
      before do
        stub_const("#{described_class}::BATCH_SIZE", 2)
      end

      it 'performs deletes in multiple batches' do
        sql_queries = ActiveRecord::QueryRecorder.new { worker.perform }.log
        delete_count = sql_queries.count { |query| query.start_with?('DELETE') }

        expect(delete_count).to eq(2)

        expect(Ci::BuildName.ids).to match_array([new_build.id])
      end
    end
  end
end
