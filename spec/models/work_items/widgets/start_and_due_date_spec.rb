# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::Widgets::StartAndDueDate, feature_category: :team_planning do
  let_it_be(:work_item) { create(:work_item, start_date: Date.today, due_date: 1.week.from_now) }

  describe '.type' do
    subject { described_class.type }

    it { is_expected.to eq(:start_and_due_date) }
  end

  describe '.quick_action_params' do
    subject { described_class.quick_action_params }

    it { is_expected.to include(:due_date) }
  end

  describe '#type' do
    subject { described_class.new(work_item).type }

    it { is_expected.to eq(:start_and_due_date) }
  end

  describe '#start_date' do
    subject { described_class.new(work_item).start_date }

    it { is_expected.to eq(work_item.start_date) }

    context 'when issues have no value for start_date fallback to dates_source' do
      before do
        work_item.create_dates_source!(start_date: work_item.start_date - 1.day)
        work_item.update!(start_date: nil)
      end

      it { is_expected.to eq(work_item.dates_source.start_date) }
    end
  end

  describe '#due_date' do
    subject { described_class.new(work_item).due_date }

    it { is_expected.to eq(work_item.due_date) }

    context 'when issues have no value for due_date fallback to dates_source' do
      before do
        work_item.create_dates_source!(due_date: work_item.due_date + 1.day)
        work_item.update!(due_date: nil)
      end

      it { is_expected.to eq(work_item.dates_source.due_date) }
    end
  end
end
