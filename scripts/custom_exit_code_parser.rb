#!/usr/bin/env ruby
# frozen_string_literal: true

# This script is a Ruby implementation of the find_custom_exit_code function from scripts/utils.sh
# It analyzes log output to determine if a job failure should be given a specific exit code
# based on the error patterns found in the log.

require 'logger'
require 'json'
require 'net/http'
require 'uri'

class CustomExitCodeParser
  ERROR_PATTERNS = {
    # Network connection errors - 110
    110 => [
      "failed to connect to 127.0.0.1",
      "failed to open tcp connection to",
      "connection reset by peer",
      "openssl::ssl::sslerror"
    ],

    # Disk space errors - 111
    111 => [
      "no space left on device"
    ],

    # Artifact transit errors - 160
    160 => [
      "error: downloading artifacts from coordinator",
      "error: uploading artifacts as \"archive\" to coordinator"
    ],

    # 5XX errors - 161
    161 => [
      "500 internal server error",
      "internal server error 500",
      "502 bad gateway",
      "502 server error",
      "502 \"bad gateway\"",
      "status code: 502",
      "503 service unavailable"
    ],

    # Gitaly spawn failure - 162
    162 => [
      "gitaly spawn failed"
    ],

    # RSpec timeout - 163
    163 => [
      "rspec suite is exceeding the 80 minute limit and is forced to exit with error"
    ],

    # Redis cluster errors - 164
    164 => [
      "redis client could not fetch cluster information: connection refused",
      "redis::cluster::commanderrorcollection",
      "clusterdown the cluster is down"
    ],

    # Segmentation fault - 165
    165 => [
      "segmentation fault"
    ],

    # File exists error - 166
    166 => [
      "error: eexist: file already exists"
    ],

    # GitLab overload - 167
    167 => [
      "fatal: remote error: gitlab is currently unable to handle this request due to load"
    ],

    # GRPC resource exhausted - 168
    168 => [
      "grpc::resourceexhausted"
    ],

    # Query limiting threshold exceeded - 169
    169 => [
      "gitlab::querylimiting::transaction::thresholdexceedederror"
    ],

    # Write protected table - 170
    170 => [
      "is write protected within this gitlab database"
    ]
  }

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
  }

  attr_reader :logger, :file_reader, :slack_notifier

  # Initialize the parser with optional dependencies for better testability
  # @param logger [Logger] Custom logger instance
  # @param file_reader [#read] Object that responds to read(path) method
  # @param slack_notifier [#notify] Object that responds to notify(exit_code, reason) method
  def initialize(options = {})
    @logger = options[:logger] || create_default_logger(options[:log_level] || Logger::INFO)
    @file_reader = options[:file_reader] || DefaultFileReader.new
    @slack_notifier = options[:slack_notifier] || SlackNotifier.new(logger)
    @enable_slack_notifications = options[:enable_slack_notifications].nil? ? true : options[:enable_slack_notifications]
  end

  # Main method to find custom exit code based on log file content
  # @param exit_code [Integer] The initial exit code
  # @param trace_file [String] Path to the trace file
  # @return [Integer] The new exit code
  def find_custom_exit_code(exit_code, trace_file)
    # Early return if exit code is 0
    return 0 if exit_code.zero?

    # Read from trace file
    content = read_trace_file(trace_file)
    return exit_code unless content

    # Check for each error pattern
    ERROR_PATTERNS.each do |code, patterns|
      if patterns.any? { |pattern| content.downcase.include?(pattern.downcase) }
        logger.error("Detected #{ALERT_REASONS[code]}. Changing exit code to #{code}.")

        if @enable_slack_notifications
          slack_notifier.notify(code, ALERT_REASONS[code])
        end

        exit_code = code
        break
      end
    end

    logger.info("Will exit with #{exit_code}")
    exit_code
  end

  private

  # Read the trace file content
  # @param trace_file [String] Path to the trace file
  # @return [String, nil] The file content or nil if file doesn't exist
  def read_trace_file(trace_file)
    unless trace_file
      logger.error("Trace file path is not set")
      return nil
    end

    begin
      file_reader.read(trace_file)
    rescue => e
      logger.error("Failed to read trace file: #{e.message}")
      nil
    end
  end

  # Create a default logger with colored output
  # @param log_level [Integer] The log level
  # @return [Logger] A configured logger
  def create_default_logger(log_level)
    logger = Logger.new($stderr)
    logger.level = log_level
    logger.formatter = proc do |severity, _, _, msg|
      color = case severity
              when 'ERROR' then "\033[0;31m" # Red
              when 'INFO' then "\033[0;33m"  # Yellow
              else "\033[0m"                 # Default
              end

      "#{color}#{msg}\033[0m\n"
    end
    logger
  end

  # Default implementation for file reading
  class DefaultFileReader
    # Read a file and return its content
    # @param path [String] Path to the file
    # @return [String] The file content
    # @raise [Errno::ENOENT] If the file doesn't exist
    def read(path)
      File.exist?(path) ? File.read(path) : raise(Errno::ENOENT, "File not found: #{path}")
    end
  end

  # Default implementation for Slack notifications
  class SlackNotifier
    # Initialize the notifier
    # @param logger [Logger] Logger instance
    def initialize(logger)
      @logger = logger
    end

    # Send a notification to Slack
    # @param exit_code [Integer] The exit code
    # @param alert_reason [String] The reason for the alert
    def notify(exit_code, alert_reason)
      slack_channel = "#dx_development-analytics_alerts"
      @logger.info("Reporting #{ENV['CI_JOB_URL']} to Slack channel #{slack_channel}")

      json_payload = build_payload(exit_code, alert_reason, slack_channel)

      begin
        send_to_slack(json_payload)
      rescue => e
        @logger.error("Failed to send Slack alert: #{e.message}")
      end
    end

    private

    # Build the JSON payload for Slack
    # @param exit_code [Integer] The exit code
    # @param alert_reason [String] The reason for the alert
    # @param slack_channel [String] The Slack channel
    # @return [Hash] The payload
    def build_payload(exit_code, alert_reason, slack_channel)
      {
        blocks: [
          {
            type: "section",
            text: {
              type: "mrkdwn",
              text: "*<#{ENV['CI_PROJECT_URL']}|#{ENV['CI_PROJECT_PATH']}> pipeline <#{ENV['CI_PIPELINE_URL']}|##{ENV['CI_PIPELINE_ID']}> needs attention*"
            }
          },
          {
            type: "section",
            fields: [
              {
                type: "mrkdwn",
                text: "*Branch:* \n`#{ENV['CI_COMMIT_REF_NAME']}`"
              },
              {
                type: "mrkdwn",
                text: "*Job:* \n<#{ENV['CI_JOB_URL']}|#{ENV['CI_JOB_NAME']}>"
              },
              {
                type: "mrkdwn",
                text: "*Error code:* \n`#{exit_code}`"
              },
              {
                type: "mrkdwn",
                text: "*Reason:* \n#{alert_reason}"
              }
            ]
          }
        ],
        channel: slack_channel
      }
    end

    # Send the payload to Slack
    # @param payload [Hash] The payload
    def send_to_slack(payload)
      return unless ENV['CI_SLACK_WEBHOOK_URL']

      uri = URI.parse(ENV['CI_SLACK_WEBHOOK_URL'])
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == 'https')

      request = Net::HTTP::Post.new(uri.request_uri)
      request.content_type = 'application/json'
      request.body = JSON.dump(payload)

      http.request(request)
    end
  end
end

# Command-line interface for the script
if __FILE__ == $PROGRAM_NAME
  require 'optparse'

  options = {
    exit_code: 1,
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

  parser = CustomExitCodeParser.new
  # Print the exit code to stdout so the shell can capture it
  puts parser.find_custom_exit_code(options[:exit_code], options[:trace_file])
end
