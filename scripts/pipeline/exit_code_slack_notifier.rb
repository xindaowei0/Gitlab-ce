#!/usr/bin/env ruby
# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

require_relative 'stdout_logger'

class ExitCodeSlackNotifier
  DEFAULT_SLACK_CHANNEL = '#dx_development-analytics_alerts'
  attr_reader :logger

  def initialize(logger = StdoutLogger)
    @logger = logger
  end

  def notify(exit_code:, alert_reason:, slack_channel: DEFAULT_SLACK_CHANNEL)
    if ENV['CI_SLACK_WEBHOOK_URL']
      json_payload = build_payload(exit_code, alert_reason, slack_channel)
      begin
        send_to_slack(json_payload)
        logger.info "Reported #{ENV['CI_JOB_URL']} to Slack channel #{slack_channel}"
      rescue StandardError => e
        logger.error "Failed to send Slack alert: #{e.message}"
      end
    else
      logger.info "CI_SLACK_WEBHOOK_URL is not set. Skipping Slack notification."
    end
  end

  private

  def build_payload(exit_code, alert_reason, slack_channel)
    {
      blocks: [
        {
          type: "section",
          text: {
            type: "mrkdwn",
            text: [
              "*<#{ENV['CI_PROJECT_URL']}|#{ENV['CI_PROJECT_PATH']}>",
              "pipeline <#{ENV['CI_PIPELINE_URL']}|##{ENV['CI_PIPELINE_ID']}> needs attention*"
            ].join(' ')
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

if __FILE__ == $PROGRAM_NAME
  require 'optparse'

  options = {
    exit_code: nil,
    alert_reason: nil,
    slack_channel: nil
  }

  OptionParser.new do |opts|
    opts.banner = "Usage: #{$PROGRAM_NAME} [options]"

    opts.on("-e", "--exit-code CODE", Integer, "Exit code to report") do |code|
      options[:exit_code] = code
    end

    opts.on("-r", "--reason REASON", String, "Alert reason") do |reason|
      options[:alert_reason] = reason
    end

    opts.on("-c", "--channel CHANNEL", String, "Slack channel to notify") do |channel|
      options[:slack_channel] = channel
    end

    opts.on("-h", "--help", "Show this help message") do
      puts opts
      exit 0
    end
  end.parse!

  # Validate required options
  missing_options = []
  missing_options << "exit-code" if options[:exit_code].nil?
  missing_options << "reason" if options[:alert_reason].nil?

  if missing_options.any?
    puts "Error: Missing required options: #{missing_options.join(', ')}"
    puts "Use --help for usage information"

    exit 1
  end

  notifier = ExitCodeSlackNotifier.new
  notifier.notify(
    exit_code: options[:exit_code],
    alert_reason: options[:alert_reason],
    slack_channel: options[:slack_channel]
  ) || true # we don't want to disrupt CI if the notification failed
end
