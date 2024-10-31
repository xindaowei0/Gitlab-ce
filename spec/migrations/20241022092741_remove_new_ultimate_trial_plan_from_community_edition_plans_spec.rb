# frozen_string_literal: true

require 'spec_helper'

require_migration!

RSpec.describe RemoveNewUltimateTrialPlanFromCommunityEditionPlans, feature_category: :plan_provisioning do
  context 'when Community Edition', unless: Gitlab.ee? do
    describe '#up' do
      before do
        schema_migrate_down!
      end

      it 'deletes the newly added row' do
        expect(new_plan).to be_present
        expect { migrate! }.to change { Plan.count }.by(-1)
        expect(new_plan).to be_nil
      end
    end

    describe '#down' do
      before do
        migrate!
      end

      it 'adds a new entry to the plans table' do
        expect(new_plan).to be_nil
        expect { schema_migrate_down! }.to change { Plan.count }.by(1)
        expect(new_plan).to be_present
      end
    end
  end

  context 'when Enterprise Edition', if: Gitlab.ee? do
    describe '#up' do
      it 'does not delete any entries from the plans table' do
        expect { migrate! }.not_to change { Plan.count }
      end
    end

    describe '#down' do
      it 'does not add any new entries to the plans table' do
        expect { schema_migrate_down! }.not_to change { Plan.count }
      end
    end
  end

  private

  def new_plan
    Plan.find_by(name: 'ultimate_trial_paid_customer')
  end
end
