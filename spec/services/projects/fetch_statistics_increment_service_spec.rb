# frozen_string_literal: true

require 'spec_helper'

module Projects
  RSpec.describe FetchStatisticsIncrementService, feature_category: :groups_and_projects do
    let(:project) { create(:project) }
    let!(:yesterday_stat) { create(:project_daily_statistic, fetch_count: 3, project: project, date: 1.day.ago) }

    describe '#execute' do
      context "when no record for today is present" do
        it 'creates a new record for today and increments fetch_count' do
          described_class.new(project).execute

          new_record = ProjectDailyStatistic.find_or_create_project_daily_statistic(project.id, Date.today)
          new_record.counter(:fetch_count).commit_increment!

          expect(new_record.fetch_count).to eq(1)
          expect(new_record.project).to eq(project)
          expect(new_record.date).to eq(Date.today)
        end
      end

      context "when today record is present" do
        let!(:project_daily_stat) { create(:project_daily_statistic, fetch_count: 5, project: project, date: Date.today) }

        before do
          described_class.new(project).execute

          project_daily_stat.counter(:fetch_count).commit_increment!
        end

        it 'increments the existing record' do
          expect(project_daily_stat.reload.fetch_count).to eq(6)
        end

        it "doesn't increment yesterday's record" do
          expect(yesterday_stat.reload.fetch_count).to eq(3)
        end
      end
    end
  end
end
