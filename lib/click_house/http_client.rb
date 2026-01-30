# frozen_string_literal: true

module ClickHouse # rubocop:disable Gitlab/BoundedContexts -- existing module
  module HttpClient
    DEFAULT_OPTIONS = {
      multipart: true,
      allow_local_requests: true,
      # override default value to be always false to allow clickhouse requests in silent mode
      silent_mode_enabled: false,
      # higher timeout for test environment
      read_timeout: Rails.env.test? ? 60 : Gitlab::HTTP::DEFAULT_TIMEOUT_OPTIONS[:read_timeout]
    }.freeze

    QUERY_PREVIEW_LENGTH = 1000
    DIAGNOSTIC_TIMEOUT = 2

    def self.build_post_proc(**additional_options)
      ->(url, headers, body) do
        options = DEFAULT_OPTIONS.merge(headers: headers, **additional_options)
        options[body.is_a?(IO) ? :body_stream : :body] = body

        if Rails.env.test?
          execute_with_diagnostics(url, options, body)
        else
          response = Gitlab::HTTP.post(url, options)
          ClickHouse::Client::Response.new(response.body, response.code, response.headers)
        end
      end
    end

    def self.execute_with_diagnostics(url, options, body)
      start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      query_preview = body.is_a?(IO) ? "[IO stream]" : body.to_s[0, QUERY_PREVIEW_LENGTH]

      response = Gitlab::HTTP.post(url, options)
      ClickHouse::Client::Response.new(response.body, response.code, response.headers)
    rescue Net::ReadTimeout, Net::OpenTimeout => e
      elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_time

      warn <<~ERROR
        [ClickHouse] TIMEOUT ERROR
        Type: #{e.class}
        URL: #{url}
        Elapsed: #{elapsed.round(2)}s
        Query (first #{QUERY_PREVIEW_LENGTH} chars): #{query_preview}

        Attempting to fetch ClickHouse diagnostics...
      ERROR

      diagnostics = fetch_diagnostics
      warn "[ClickHouse] Diagnostics:\n#{diagnostics}"

      raise
    end

    def self.fetch_diagnostics
      db_config = ClickHouse::Client.configuration.databases[:main]
      return "No ClickHouse database configured" unless db_config

      diagnostic_url = db_config.url
      return "No ClickHouse URL configured" unless diagnostic_url

      query = <<~SQL
        SELECT
          query_id,
          substring(query, 1, 500) AS query_preview,
          round(elapsed, 2) AS elapsed_seconds,
          formatReadableSize(memory_usage) AS memory,
          read_rows,
          written_rows
        FROM system.processes
        FORMAT PrettyCompact
      SQL

      response = Gitlab::HTTP.post(
        diagnostic_url,
        body: query,
        timeout: DIAGNOSTIC_TIMEOUT,
        allow_local_requests: true
      )

      response.body.presence || "No active queries found in system.processes"
    rescue StandardError => e
      "Failed to fetch diagnostics: #{e.class} - #{e.message}"
    end
  end
end
