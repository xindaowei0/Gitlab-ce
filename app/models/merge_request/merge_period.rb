class MergeRequest::MergePeriod < ApplicationRecord # rubocop:disable Style/ClassAndModuleChildren -- keep consistency with other MergeRequest classes
  include StripAttribute
  include Gitlab::Utils::StrongMemoize

  self.table_name = 'merge_request_merge_periods'

  belongs_to :merge_request, optional: false, inverse_of: :merge_periods, class_name: 'MergeRequest'

  strip_attributes! :period_start, :period_end, :cron_timezone

  validates :period_start, cron: true, presence: true
  validates :period_end, cron: true, presence: true
  validates :cron_timezone,
    cron_period_timezone: { start_field: :period_start, end_field: :period_end, timezone_field: :cron_timezone }, presence: true

  def time_start
    Gitlab::SafeRequestStore.fetch("merge_request:merge_period:#{id}:time_start") do
      period_start_parsed_cron.previous_time_from(time_zone_now)
    end
  end

  def time_end_from_start
    Gitlab::SafeRequestStore.fetch("merge_request:merge_period:#{id}:time_end_from_start") do
      period_end_parsed_cron.next_time_from(time_start)
    end
  end

  def within_merge_period?
    time_start <= time_zone_now && time_zone_now <= time_end_from_start
  end

  private

  def period_start_parsed_cron
    Gitlab::Ci::CronParser.new(period_start, cron_timezone)
  end
  strong_memoize_attr :period_start_parsed_cron

  def period_end_parsed_cron
    Gitlab::Ci::CronParser.new(period_end, cron_timezone)
  end
  strong_memoize_attr :period_end_parsed_cron

  def time_zone_now
    Time.zone.now
  end
  strong_memoize_attr :time_zone_now
end
