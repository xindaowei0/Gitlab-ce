#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative 'exit_code_slack_notifier'
require_relative 'stdout_logger'

class ExitCodeParser
  ERROR_PATTERNS = {
    110 => [
      "failed to connect to 127.0.0.1",
      "failed to open tcp connection to",
      "connection reset by peer",
      "openssl::ssl::sslerror"
    ],

    111 => [
      "no space left on device"
    ],

    160 => [
      "error: downloading artifacts from coordinator",
      "error: uploading artifacts as \"archive\" to coordinator"
    ],

    161 => [
      "500 internal server error",
      "internal server error 500",
      "502 bad gateway",
      "502 server error",
      "502 \"bad gateway\"",
      "status code: 502",
      "503 service unavailable"
    ],

    162 => [
      "gitaly spawn failed"
    ],

    163 => [
      "rspec suite is exceeding the 80 minute limit and is forced to exit with error"
    ],

    164 => [
      "redis client could not fetch cluster information: connection refused",
      "redis::cluster::commanderrorcollection",
      "clusterdown the cluster is down"
    ],

    165 => [
      "segmentation fault"
    ],

    166 => [
      "error: eexist: file already exists"
    ],

    167 => [
      "fatal: remote error: gitlab is currently unable to handle this request due to load"
    ],

    168 => [
      "grpc::resourceexhausted"
    ],

    169 => [
      "gitlab::querylimiting::transaction::thresholdexceedederror"
    ],

    170 => [
      "is write protected within this gitlab database"
    ]
  }.freeze

  # Please keep this list in sync with the documentation in
  # doc/development/pipelines/internals.md
  ALERT_REASONS = {
    110 => "Network connection error",
    111 => "Low disk space",
    160 => "Artifact transit error",
    161 => "5XX error",
    162 => "Gitaly spawn failure",
    163 => "RSpec taking longer than 80 minutes and forced to fail.",
    164 => "Redis cluster error",
    165 => "Segmentation fault",
    166 => "EEXIST: file already exists",
    167 => "gitlab.com overload",
    168 => "GRPC::ResourceExhausted",
    169 => "Gitlab::QueryLimiting::Transaction::ThresholdExceededError",
    170 => "SQL table is write-protected"
  }.freeze

  # Lines that indicate test descriptions which should be ignored for error pattern matching
  TEST_DESCRIPTION_MARKERS = [
    "exception_class:",
    "raises ",
    "detects ",
    "returns ",
    "includes ",
    "has ",
    "with ",
    "when "
  ].freeze

  attr_reader :logger, :file_reader, :slack_notifier

  # Initialize the parser with optional dependencies for testability
  def initialize(options = {})
    @logger = options[:logger] || StdoutLogger
    @file_reader = options[:file_reader] || FileReader.new
    @slack_notifier = options[:slack_notifier] || ExitCodeSlackNotifier.new
  end

  # @param exit_code [Integer] The initial exit code
  # @param trace_file [String] Path to the trace file
  # @return [Integer] The new exit code
  def find_custom_exit_code(exit_code, trace_file)
    return 0 if exit_code == 0

    content = read_trace_file(trace_file)
    return exit_code unless content

    # search for error patterns outside of rspec test description
    is_rspec_job = content.downcase.include?('rspec')
    filtered_content = is_rspec_job ? filter_test_descriptions(content) : content

    ERROR_PATTERNS.each do |code, patterns|
      next unless patterns.any? { |pattern| filtered_content.downcase.include?(pattern.downcase) }

      logger.error("Detected #{ALERT_REASONS[code]}. Changing exit code to #{code}.")

      if ENV['CI_SLACK_WEBHOOK_URL']
        slack_notifier.notify(
          exit_code: code,
          alert_reason: ALERT_REASONS[code]
        )
      end

      exit_code = code
      break
    end

    logger.info("Will exit with #{exit_code}")
    exit_code
  end

  private

  def filter_test_descriptions(content)
    lines = content.split("\n")
    filtered_lines = []
    skip_line = false

    lines.each do |line|
      # Check if this line is the start of a test description
      if TEST_DESCRIPTION_MARKERS.any? { |marker| line.strip.start_with?(marker) }
        skip_line = true
      # End of test description section when we hit a blank line
      elsif skip_line && line.strip.empty?
        skip_line = false
      end

      # Only include lines that aren't part of test descriptions
      filtered_lines << line unless skip_line
    end

    filtered_lines.join("\n")
  end

  def read_trace_file(trace_file)
    unless trace_file
      logger.error("Trace file path is not set")
      return
    end

    begin
      file_reader.read(trace_file)
    rescue StandardError => e
      logger.error("Failed to read trace file: #{e.message}")
      nil
    end
  end

  class FileReader
    def read(path)
      File.exist?(path) ? File.read(path) : raise(Errno::ENOENT, "File not found: #{path}")
    end
  end
end

if __FILE__ == $PROGRAM_NAME
  require 'optparse'

  options = {
    exit_code: 0,
    trace_file: 'stdout_stderr_log.out'
  }

  OptionParser.new do |opts|
    opts.banner = "Usage: #{$PROGRAM_NAME} [options]"

    opts.on("-e", "--exit-code CODE", Integer, "Initial exit code") do |code|
      options[:exit_code] = code
    end

    opts.on("-f", "--trace-file FILE", "Path to trace file") do |file|
      options[:trace_file] = file
    end

    opts.on("-h", "--help", "Show this help message") do
      puts opts
      exit 0
    end
  end.parse!

  parser = ExitCodeParser.new
  # Print the exit code to stdout so the shell can capture it
  puts parser.find_custom_exit_code(options[:exit_code], options[:trace_file])
end
