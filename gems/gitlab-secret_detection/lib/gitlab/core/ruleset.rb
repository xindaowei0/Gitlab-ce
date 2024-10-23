# frozen_string_literal: true

require 'toml-rb'
require 'logger'

module Gitlab
  module SecretDetection
    module Core
      class Ruleset
        # file path where the secrets ruleset file is located
        RULESET_FILE_PATH = File.expand_path('gitleaks.toml', __dir__)

        def initialize(path: RULESET_FILE_PATH, logger: Logger.new($stdout))
          @path = path
          @logger = logger
        end

        def rules(force_fetch: false)
          return @rule_data unless @rule_data.nil? || force_fetch

          @rule_data = parse_ruleset
        end

        private

        attr_reader :path, :logger

        # parses given ruleset file and returns the parsed rules
        def parse_ruleset
          # rule_file_content = File.read(path)
          rules_data = TomlRB.load_file(path, symbolize_keys: true).freeze
          rules_data[:rules].freeze
        rescue StandardError => e
          logger.error "Failed to parse secret detection ruleset from '#{path}' path: #{e}"
          raise Core::Scanner::RulesetParseError
        end
      end
    end
  end
end
