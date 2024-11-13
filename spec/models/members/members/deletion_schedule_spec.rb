# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Members::DeletionSchedule, feature_category: :seat_cost_management do
  describe 'associations' do
    it { is_expected.to belong_to(:namespace).required }
    it { is_expected.to belong_to(:user).required }
    it { is_expected.to belong_to(:scheduled_by).required }
  end

  describe 'validations' do
    let_it_be(:existing) { create(:members_deletion_schedules) }

    subject(:deletion_schedule) do
      build(:members_deletion_schedules, user: existing.user, namespace: existing.namespace)
    end

    it 'validates uniqueness of user and namespace' do
      expect(deletion_schedule).to be_invalid
      expect(deletion_schedule.errors.full_messages).to eq ["User already scheduled for deletion"]
    end
  end
end
