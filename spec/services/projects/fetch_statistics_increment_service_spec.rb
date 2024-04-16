# frozen_string_literal: true

require 'spec_helper'

module Projects
  RSpec.describe FetchStatisticsIncrementService, feature_category: :groups_and_projects do
    let(:project) { create(:project) }

    describe '#execute' do
      subject { described_class.new(project).execute }

      it 'increment today statistic' do
        today_stat = instance_double(ProjectDailyStatistic, increment_fetch_count!: true, date: Date.today, project: project)
        allow(ProjectDailyStatistic).to receive(:find_or_create_project_daily_statistic).and_return(today_stat)

        expect(today_stat).to receive(:increment_fetch_count!)
        subject
      end
    end
  end
end
