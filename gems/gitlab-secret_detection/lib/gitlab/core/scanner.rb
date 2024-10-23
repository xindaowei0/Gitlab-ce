# frozen_string_literal: true

require 're2'
require 'logger'
require 'timeout'
require 'English'
require 'parallel'

module Gitlab
  module SecretDetection
    module Core
      # Scan is responsible for running Secret Detection scan operation
      class Scanner
        # RulesetParseError is thrown when the code fails to parse the
        # ruleset file from the given path
        RulesetParseError = Class.new(StandardError)

        # RulesetCompilationError is thrown when the code fails to compile
        # the predefined rulesets
        RulesetCompilationError = Class.new(StandardError)

        # default time limit(in seconds) for running the scan operation per invocation
        DEFAULT_SCAN_TIMEOUT_SECS = 180 # 3 minutes
        # default time limit(in seconds) for running the scan operation on a single payload
        DEFAULT_PAYLOAD_TIMEOUT_SECS = 30 # 30 seconds
        # Tags used for creating default pattern matcher
        DEFAULT_PATTERN_MATCHER_TAGS = ['gitlab_blocking'].freeze
        # Max no of child processes to spawn per request
        # ref: https://gitlab.com/gitlab-org/gitlab/-/issues/430160
        MAX_PROCS_PER_REQUEST = 5
        # Minimum cumulative size of the payloads required to spawn and
        # run the scan within a new subprocess.
        MIN_CHUNK_SIZE_PER_PROC_BYTES = 2_097_152 # 2MiB
        # Whether to run scan in subprocesses or not. Default is false.
        RUN_IN_SUBPROCESS = false

        # Initializes the instance with logger along with following operations:
        # 1. Extract keywords from the parsed ruleset to use it for matching keywords before regex operation.
        # 2. Build and Compile rule regex patterns obtained from the ruleset with +DEFAULT_PATTERN_MATCHER_TAGS+
        # tags. Raises +RulesetCompilationError+ in case the regex pattern compilation fails.
        def initialize(rules:, logger: Logger.new($stdout))
          @logger = logger
          @rules = rules
          @keywords = create_keywords(rules)
          @default_keyword_matcher = build_keyword_matcher(
            tags: DEFAULT_PATTERN_MATCHER_TAGS,
            include_missing_tags: false
          )
          @default_pattern_matcher = build_pattern_matcher(
            tags: DEFAULT_PATTERN_MATCHER_TAGS,
            include_missing_tags: false
          ) # includes only gitlab_blocking rules
        end

        # Runs Secret Detection scan on the list of given payloads. Both the total scan duration and
        # the duration for each payload is time bound via +timeout+ and +payload_timeout+ respectively.
        #
        # +payloads+:: Array of payloads where each payload should have `id` and `data` properties.
        # +timeout+:: No of seconds(accepts floating point for smaller time values) to limit the total scan duration
        # +payload_timeout+:: No of seconds(accepts floating point for smaller time values) to limit
        #                  the scan duration on each payload
        # +raw_value_exclusions:+:: Array of raw values to exclude from the scan.
        # +rule_exclusions+:: Array of rules to exclude from the ruleset used for the scan. Each rule is represented
        #           by its ID. For example: `gitlab_personal_access_token` for representing Gitlab Personal Access
        #           Token. By default, no rule is excluded from the ruleset.
        # +tags+:: Array of tag values to filter from the default ruleset when determining the rules used for the scan.
        #           For example: Add `gitlab_blocking` to include only rules for Push Protection. Defaults to
        #           [`gitlab_blocking`] (+DEFAULT_PATTERN_MATCHER_TAGS+).
        #
        # NOTE:
        # Running the scan in fork mode primarily focuses on reducing the memory consumption of the scan by
        # offloading regex operations on large payloads to sub-processes. However, it does not assure the improvement
        # in the overall latency of the scan, specifically in the case of smaller payloads, where the overhead of
        # forking a new process adds to the overall latency of the scan instead. More reference on Subprocess-based
        # execution is found here: https://gitlab.com/gitlab-org/gitlab/-/issues/430160.
        #
        # Returns an instance of Gitlab::SecretDetection::Core::Response by following below structure:
        # {
        #     status: One of the Core::Status values
        #     results: [SecretDetection::Finding]
        # }
        #
        def secrets_scan(
          payloads,
          timeout: DEFAULT_SCAN_TIMEOUT_SECS,
          payload_timeout: DEFAULT_PAYLOAD_TIMEOUT_SECS,
          raw_value_exclusions: [],
          rule_exclusions: [],
          tags: DEFAULT_PATTERN_MATCHER_TAGS,
          subprocess: RUN_IN_SUBPROCESS
        )

          return Core::Response.new(Core::Status::INPUT_ERROR) unless validate_scan_input(payloads)

          # assign defaults since grpc passing zero timeout value to `Timeout.timeout(..)` makes it effectively useless.
          timeout = DEFAULT_SCAN_TIMEOUT_SECS unless timeout.positive?
          payload_timeout = DEFAULT_PAYLOAD_TIMEOUT_SECS unless payload_timeout.positive?
          tags = DEFAULT_PATTERN_MATCHER_TAGS if tags.empty?

          Timeout.timeout(timeout) do
            keyword_matcher = build_keyword_matcher(tags:)

            matched_payloads = filter_by_keywords(keyword_matcher, payloads)

            next Core::Response.new(Core::Status::NOT_FOUND) if matched_payloads.empty?

            scan_args = {
              payloads: matched_payloads, payload_timeout:,
              pattern_matcher: build_pattern_matcher(tags:),
              raw_value_exclusions:, rule_exclusions:
            }

            secrets = subprocess ? run_scan_within_subprocess(**scan_args) : run_scan(**scan_args)

            scan_status = overall_scan_status(secrets)

            Core::Response.new(scan_status, secrets)
          end
        rescue Timeout::Error => e
          logger.error "Secret detection operation timed out: #{e}"

          Core::Response.new(Core::Status::SCAN_TIMEOUT)
        end

        private

        attr_reader :logger, :rules, :keywords, :default_pattern_matcher, :default_keyword_matcher

        # Builds RE2::Set pattern matcher for the given combination of rules
        # and tags. It also allows a choice(via `include_missing_tags`) to consider rules
        # for pattern matching that do not have `tags` property defined. If the given tags
        # are same as +DEFAULT_PATTERN_MATCHER_TAGS+ then returns the eagerly loaded default
        # pattern matcher created during initialization.
        def build_pattern_matcher(tags:, include_missing_tags: false)
          return default_pattern_matcher if tags.eql?(DEFAULT_PATTERN_MATCHER_TAGS) && !default_pattern_matcher.nil?

          matcher = RE2::Set.new

          rules.each do |rule|
            rule_tags = rule[:tags]

            include_rule = if tags.empty?
                             true
                           elsif rule_tags
                             tags.intersect?(rule_tags)
                           else
                             include_missing_tags
                           end

            matcher.add(rule[:regex]) if include_rule
          end

          unless matcher.compile
            logger.error "Failed to compile secret detection rulesets in RE::Set"

            raise RulesetCompilationError
          end

          matcher
        end

        # Creates and returns the unique set of rule matching keywords
        def create_keywords(rules)
          secrets_keywords = Set.new

          rules.each do |rule|
            secrets_keywords.merge rule[:keywords] unless rule[:keywords].nil?
          end

          secrets_keywords.freeze
        end

        def build_keyword_matcher(tags:, include_missing_tags: false)
          return default_keyword_matcher if tags.eql?(DEFAULT_PATTERN_MATCHER_TAGS) && !default_keyword_matcher.nil?

          include_keywords = Set.new

          rules.each do |rule|
            rule_tags = rule.fetch(:tags, [])

            next if rule_tags.empty? && !include_missing_tags
            next unless rule_tags.intersect?(tags)

            include_keywords.merge(rule[:keywords]) unless rule[:keywords].nil?
          end

          return nil if include_keywords.empty?

          keywords_regex = include_keywords.join('|')

          RE2("\\b(#{keywords_regex})")
        end

        def filter_by_keywords(keyword_matcher, payloads)
          return [] if keyword_matcher.nil?

          matched_payloads = []
          payloads.each do |payload|
            next unless keyword_matcher.partial_match?(payload.data)

            matched_payloads << payload
          end

          matched_payloads.freeze
        end

        # Runs the secret detection scan on the given list of payloads. It accepts
        # literal values to exclude from the input before the scan, also SD rules to exclude during
        # the scan when performed on the payloads.
        def run_scan(
          payloads:, payload_timeout:, pattern_matcher:, raw_value_exclusions: [], rule_exclusions: [])
          payloads.flat_map do |payload|
            Timeout.timeout(payload_timeout) do
              find_secrets_in_payload(
                payload:,
                pattern_matcher:,
                raw_value_exclusions:, rule_exclusions:
              )
            end
          rescue Timeout::Error => e
            logger.error "Secret Detection scan timed out on the payload(id:#{payload.id}): #{e}"
            Core::Finding.new(payload.id,
              Core::Status::PAYLOAD_TIMEOUT)
          end
        end

        def run_scan_within_subprocess(
          payloads:, payload_timeout:, pattern_matcher:, raw_value_exclusions: [],
          rule_exclusions: [])
          payload_sizes = payloads.map(&:size)
          grouped_payload_indices = group_by_chunk_size(payload_sizes)

          grouped_payloads = grouped_payload_indices.map { |idx_arr| idx_arr.map { |i| payloads[i] } }

          found_secrets = Parallel.flat_map(
            grouped_payloads,
            in_processes: MAX_PROCS_PER_REQUEST,
            isolation: true # do not reuse sub-processes
          ) do |grouped_payload|
            grouped_payload.flat_map do |payload|
              Timeout.timeout(payload_timeout) do
                find_secrets_in_payload(
                  payload:,
                  pattern_matcher:,
                  raw_value_exclusions:, rule_exclusions:
                )
              end
            rescue Timeout::Error => e
              logger.error "Secret Detection scan timed out on the payload(id:#{payload.id}): #{e}"
              Core::Finding.new(payload.id, Core::Status::PAYLOAD_TIMEOUT)
            end
          end

          found_secrets.freeze
        end

        # Finds secrets in the given payload guarded with a timeout as a circuit breaker. It accepts
        # literal values to exclude from the input before the scan, also SD rules to exclude during
        # the scan.
        def find_secrets_in_payload(payload:, pattern_matcher:, raw_value_exclusions: [], rule_exclusions: [])
          findings = []

          payload.data
                 .each_line($INPUT_RECORD_SEPARATOR, chomp: true)
                 .each_with_index do |line, index|
            unless raw_value_exclusions.empty?
              raw_value_exclusions.each do |value|
                line.gsub!(value, '') # replace input that doesn't contain allowed value in it
              end
            end

            next if line.empty?

            line_no = index + 1

            matches = pattern_matcher.match(line, exception: false) # returns indices of matched patterns

            matches.each do |match_idx|
              rule = rules[match_idx]

              next if rule_exclusions.include?(rule[:id])

              findings << Core::Finding.new(payload.id, Core::Status::FOUND, line_no, rule[:id], rule[:description])
            end
          end

          findings.freeze
        rescue StandardError => e
          logger.error "Secret Detection scan failed on the payload(id:#{payload.id}): #{e}"

          Core::Finding.new(payload.id, Core::Status::SCAN_ERROR)
        end

        # Validates the given payloads by verifying the type and
        # presence of `id` and `data` fields necessary for the scan
        def validate_scan_input(payloads)
          return false if payloads.nil? || !payloads.instance_of?(Array)

          payloads.all? do |payload|
            payload.respond_to?(:id) && payload.respond_to?(:data)
          end
        end

        # Returns the status of the overall scan request
        # based on the detected secret findings found in the input payloads
        def overall_scan_status(found_secrets)
          return Core::Status::NOT_FOUND if found_secrets.empty?

          timed_out_payloads = found_secrets.count { |el| el.status == Core::Status::PAYLOAD_TIMEOUT }

          case timed_out_payloads
          when 0
            Core::Status::FOUND
          when found_secrets.length
            Core::Status::SCAN_TIMEOUT
          else
            Core::Status::FOUND_WITH_ERRORS
          end
        end

        # This method accepts an array of payload sizes(in bytes) and groups them into an array
        # of arrays structure where each element is the group of indices of the input
        # array whose cumulative payload sizes has at least +MIN_CHUNK_SIZE_PER_PROC_BYTES+
        def group_by_chunk_size(payload_size_arr)
          cumulative_size = 0
          chunk_indexes = []
          chunk_idx_start = 0

          payload_size_arr.each_with_index do |size, index|
            cumulative_size += size
            next unless cumulative_size >= MIN_CHUNK_SIZE_PER_PROC_BYTES

            chunk_indexes << (chunk_idx_start..index).to_a

            chunk_idx_start = index + 1
            cumulative_size = 0
          end

          if cumulative_size.positive? && (chunk_idx_start < payload_size_arr.length)
            chunk_indexes << if chunk_idx_start == payload_size_arr.length - 1
                               [chunk_idx_start]
                             else
                               (chunk_idx_start..payload_size_arr.length - 1).to_a
                             end
          end

          chunk_indexes
        end
      end
    end
  end
end
