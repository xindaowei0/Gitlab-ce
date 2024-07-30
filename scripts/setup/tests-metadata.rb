#!/usr/bin/env ruby
# frozen_string_literal: true

require 'fileutils'

TestsMetadata = Struct.new(
  :mode,
  :knapsack_report_path, :flaky_report_path, :fast_quarantine_path,
  :average_knapsack,
  keyword_init: true) do
  def main
    abort "Unknown mode: `#{mode}`. It must be `retrieve` or `update`." unless
      mode == 'retrieve' || mode == 'update'

    prepare_directories
    retrieve
    update if mode == 'update'
  end

  private

  attr_reader :tasks

  def prepare_directories
    FileUtils.mkdir_p([
      File.dirname(knapsack_report_path),
      File.dirname(flaky_report_path),
      File.dirname(fast_quarantine_path)
    ])
  end

  def retrieve
    async_curl_download(
      url: "https://gitlab-org.gitlab.io/gitlab/#{knapsack_report_path}",
      path: knapsack_report_path,
      default_value: '{}'
    )

    async_curl_download(
      url: "https://gitlab-org.gitlab.io/gitlab/#{flaky_report_path}",
      path: flaky_report_path,
      default_value: '{}'
    )

    async_curl_download(
      url: "https://gitlab-org.gitlab.io/quality/engineering-productivity/fast-quarantine/#{fast_quarantine_path}",
      path: fast_quarantine_path,
      default_value: ''
    )

    join
  end

  def update
    update_knapsack_report
    update_flaky_report
    # Prune flaky tests that weren't flaky in the last 7 days, *after* updating the flaky tests detected
    # in this pipeline, so that first_flaky_at for tests that are still flaky is maintained.
    prune_flaky_report
  end

  def update_knapsack_report
    new_reports = Dir["#{File.dirname(knapsack_report_path)}/rspec*.json"]

    if average_knapsack
      system_abort_if_failed(%W[
        scripts/pipeline/average_reports.rb
        -i #{knapsack_report_path}
        -n #{new_reports.join(',')}
      ])
    else
      system_abort_if_failed(%W[
        scripts/merge-reports
        #{knapsack_report_path}
        #{new_reports.join(' ')}
      ])
    end
  end

  def update_flaky_report
    new_reports = Dir["#{File.dirname(flaky_report_path)}/all_*.json"]

    system_abort_if_failed(%W[
      scripts/merge-reports
      #{flaky_report_path}
      #{new_reports.join(' ')}
    ])
  end

  def prune_flaky_report
    system_abort_if_failed(%W[
      scripts/flaky_examples/prune-old-flaky-examples
      #{flaky_report_path}
    ])
  end

  def async_curl_download(url:, path:, default_value:)
    if force_download? || File.exist?(path) # rubocop:disable Style/GuardClause -- This is easier to read
      async do
        system(*%W[curl --fail --location -o #{path} #{url}]) ||
          File.write(path, default_value)
      end
    end
  end

  def force_download?
    mode == 'retrieve'
  end

  def system_abort_if_failed(command)
    system(*command) || abort("Command failed for: #{command.join(' ')}")
  end

  def async(&task)
    (@tasks ||= []) << Thread.new(&task)
  end

  def join
    tasks.each(&:join)
  end
end

if $PROGRAM_NAME == __FILE__
  TestsMetadata.new(
    mode: ARGV.first,
    knapsack_report_path: ENV['KNAPSACK_RSPEC_SUITE_REPORT_PATH'] ||
      'knapsack/report-master.json',
    flaky_report_path: ENV['FLAKY_RSPEC_SUITE_REPORT_PATH'] ||
      'rspec/flaky/report-suite.json',
    fast_quarantine_path: ENV['RSPEC_FAST_QUARANTINE_PATH'] ||
      'rspec/fast_quarantine-gitlab.txt',
    average_knapsack: ENV['AVERAGE_KNAPSACK_REPORT'] == 'true'
  ).main
end
