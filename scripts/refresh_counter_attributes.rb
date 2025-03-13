#!/usr/bin/env ruby
# frozen_string_literal: true

# This class refreshes all counter attributes
require 'optparse'
require_relative "../config/environment"

class RefreshCounterAttributes
  DEFAULT_OPTIONS = {
    date: 1.day.ago
  }.freeze

  def initialize(options)
    @date = options.delete(:date)
  end

  def execute
    puts "Refreshing counts from #{date}"
    puts "Refreshing ProjectDailyStatistic"
    ::ProjectDailyStatistic.gt_or_eq(date).find_each do |record|
      counter = Gitlab::Counters::BufferedCounter.new(record, :fetch_count)
      FlushCounterIncrementsWorker.perform_async(record.class.name, record.id, 'fetch_count') if counter.get
    end

    puts "Refreshing Project::DataTransfer"
    ::Projects::DataTransfer.gt_or_eq(date).find_each do |record|
      counter_attributes = %i[repository_egress artifacts_egress packages_egress registry_egress]

      counter_attributes.each do |attribute|
        counter = Gitlab::Counters::BufferedCounter.new(record, :attribute)
        FlushCounterIncrementsWorker.perform_async(record.class.name, record.id, attribute.to_s) if counter.get
      end
    end
  rescue StandardError => e
    puts "Error: #{e}"
  end

  private

  attr_reader :date
end

if $PROGRAM_NAME == __FILE__
  options = RefreshCounterAttributes::DEFAULT_OPTIONS.dup

  OptionParser.new do |opts|
    opts.on("-d", "--date YYYY-MM-DD", String, "A start timestamp") do |value|
      options[:date] = value.to_time
    end

    opts.on("-h", "--help", "Prints this help") do
      puts opts
      exit
    end
  end.parse!

  RefreshCounterAttributes.new(options).execute
end
