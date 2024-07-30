# frozen_string_literal: true

require 'fileutils'
require 'cgi'
require 'httparty'
require 'json'

module Keeps
  # This is an implementation of a ::Gitlab::Housekeeper::Keep. This keep will locate any featrure flag definition file
  # that were added at least `<CUTOFF_MILESTONE_OLD> milestones` ago and remove the definition file.
  #
  # You can run it individually with:
  #
  # ```
  # bundle exec gitlab-housekeeper -d \
  #   -r keeps/delete_old_feature_flags.rb \
  #   -k Keeps::DeleteOldFeatureFlags
  # ```
  # rubocop:disable Gitlab/HTTParty -- Don't use GitLab dependencies
  # rubocop:disable Gitlab/Json -- Don't use GitLab dependencies
  class DeleteOldFeatureFlagsNonDiff < ::Gitlab::Housekeeper::Keep
    CUTOFF_MILESTONE_OLD = 12
    GREP_IGNORE = [
      'locale/',
      'db/structure.sql'
    ].freeze
    API_BASE_URI = 'https://gitlab.com/api/v4'
    ROLLOUT_ISSUE_URL_REGEX = %r{\Ahttps://gitlab\.com/(?<project_path>.*)/-/issues/(?<issue_iid>\d+)\z}

    FeatureFlag = Struct.new(
      :name,
      :feature_issue_url,
      :introduced_by_url,
      :rollout_issue_url,
      :milestone,
      :group,
      :type,
      :default_enabled,
      keyword_init: true
    )

    def initialize(filter_identifiers: nil)
      @filter_identifiers = filter_identifiers
    end

    def each_change
      each_feature_flag do |feature_flag_yaml_file, feature_flag_definition|
        feature_flag = FeatureFlag.new(feature_flag_definition)

        if feature_flag.milestone.nil?
          puts "#{feature_flag.name} has no milestone set!"
          next
        end

        next unless before_cuttoff?(feature_flag.milestone)

        change = ::Gitlab::Housekeeper::Change.new
        # feature_flag_default_enabled = feature_flag_definition[:default_enabled]
        # feature_flag_gitlab_com_state = fetch_gitlab_com_state(feature_flag.name)

        # TODO: Handle the different cases of default_enabled vs enabled/disabled on GitLab.com

        # # Finalize the migration
        change.title = "Delete the `#{feature_flag.name}` feature flag introduced in #{feature_flag.milestone}"

        change.identifiers = [self.class.name.demodulize, feature_flag.name]

        next unless change.matches_filters?(@filter_identifiers)

        # rubocop:disable Gitlab/DocUrl -- Not running inside rails application
        change.description = <<~MARKDOWN
        This feature flag was introduced more than #{CUTOFF_MILESTONE_OLD} milestones ago.

        As part of our process we want to ensure [feature flags don't stay too long in the codebase](https://docs.gitlab.com/ee/development/feature_flags/#types-of-feature-flags).

        <details><summary>Mentions of the feature flag (click to expand)</summary>

        ```
        #{feature_flag_grep(feature_flag.name)}
        ```

        </details>

        This merge request was created using the
        [gitlab-housekeeper](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/139492)
        gem.
        #{assign_command(feature_flag.rollout_issue_url)}
        MARKDOWN
        # rubocop:enable Gitlab/DocUrl

        FileUtils.rm(feature_flag_yaml_file)

        change.changed_files = [feature_flag_yaml_file]

        files_mentioning_feature_flag(feature_flag.name).each do |file|
          full_file_content = File.read(file)

          extract_snippets_referencing_feature_flag(file, feature_flag.name).each do |snippet|
            new_content = ai_substitute(file, snippet, feature_flag.name)

            if new_content
              full_file_content = full_file_content.sub(snippet, new_content)
            end
          end

          File.open(file, 'w') { |f| f.write(full_file_content) }

          change.changed_files << file
        end

        ruby_changed_files = change.changed_files.filter { |f| f.end_with?('.rb') }

        rubocop_result = rubocop_changes(ruby_changed_files)

        yield(change)
      end
    end

    def rubocop_changes(files)
      begin
      Gitlab::Housekeeper::Shell.execute(
        # TODO: Need to deal with the fact that this is an old gemfile and you may not even have the right version of
        # bundler installed or the right gems
        'bundle', 'exec', 'rubocop', '-a', *files)
        true
      rescue ::Gitlab::Housekeeper::Shell::Error
        false
      end
    end

    def ai_substitute(file_name, snippet, feature_flag_name)
      message = claude_api_message(ai_prompt_remove_feature_flag(file_name, snippet, feature_flag_name))

      extract_code_from_message(message)
    end

    def extract_code_from_message(message)
      match_data = message.match(/```(.*)```/m)

      if match_data
        match_data[1]
      end
    end

    def before_cuttoff?(milestone)
      Gem::Version.new(milestone) < Gem::Version.new(milestone_ago(current_milestone, CUTOFF_MILESTONE_OLD))
    end

    def claude_api_message(message)
      response = HTTParty.post(
        'https://api.anthropic.com/v1/messages',
        body: {
          model: 'claude-2.1',
          max_tokens: 2048,
          messages: [ { role: 'user', content: message } ]
        }.to_json,
        headers: {
          'Content-Type' => 'application/json',
          'x-api-key' => anthropic_api_key,
          'anthropic-version' => '2023-06-01',
          'anthropic-beta' => 'messages-2023-12-15'
        },
      )

      unless (200..299).cover?(response.code)
        raise Error,
          "Failed with response code: #{response.code} and body:\n#{response.body}"
      end

      puts response['content'][0]['text']
      response['content'][0]['text']
    end

    def anthropic_api_key
      @anthropic_api_key ||= ENV.fetch('ANTHROPIC_API_KEY')
    end

    def ai_prompt_remove_feature_flag(file_name, snippet, feature_flag_name)
      prompt = <<~PROMPT
      Your job is to remove old feature flags from Ruby code. The feature flag has already been enabled and any references to it should be removed and any dead code paths that are only used when the feature flag is disabled should also be removed. For example if you were dealing with code like:

      ```
      if Feature.enabled?(:#{feature_flag_name})
        do_something
      else
        do_something_else
      end
      ```

      then you should be returning:

      ```
      do_something
      ```

      The feature flag is called is called `#{feature_flag_name}`. Feature flags are checked using `Feature.enabled?(:#{feature_flag_name})` and stubbed in tests using `stub_feature_flag`. If you see code that does not use the feature flag you should return the code unchanged exactly as it was. Branches of tests that have stubbed the feature flag as disabled should be entirely removed.

      You must return only the updated code. All the rest of the code should not be changed as it will be used to exactly replace the snippet in the file. You should also ensure that indentation is preserved in your response. The code referencing the feature flag is in a file named `#{file_name}` and the snippet of code referencing the feature flag is below:

      ```
      #{snippet}
      ```
      PROMPT

      puts prompt
      prompt
    end

    def fetch_gitlab_com_state(feature_flag_name)
      # TBD
    end

    def feature_flag_grep(feature_flag_name)
      Gitlab::Housekeeper::Shell.execute(
        'git',
        'grep',
        '--heading',
        '--line-number',
        '--break',
        feature_flag_name,
        '--',
        *(GREP_IGNORE.map { |path| ":^#{path}" })
      )
    end

    def extract_snippets_referencing_feature_flag(file, feature_flag_name)
      Gitlab::Housekeeper::Shell.execute(
        'git',
        'grep',
        '-h', # Dont include file name
        '-C', '20',
        feature_flag_name,
        '--',
        file).split("\n--\n")
    end

    def files_mentioning_feature_flag(feature_flag_name)
      Gitlab::Housekeeper::Shell.execute(
        'git',
        'grep',
        '--name-only',
        feature_flag_name,
        '--',
        *(GREP_IGNORE.map { |path| ":^#{path}" })
      ).split("\n")
    end

    def current_milestone
      milestone = File.read(File.expand_path('../VERSION', __dir__))
      milestone.gsub(/^(\d+\.\d+).*$/, '\1').chomp
    end

    def milestone_ago(milestone, num_milestones)
      major, minor = milestone.split(".").map(&:to_i)

      older_major =
        if minor >= num_milestones
          major
        else
          major - (((num_milestones - minor - 1) / 13) + 1)
        end

      older_minor = (0..12).to_a[(minor - num_milestones) % 13]

      [older_major, older_minor].join(".")
    end

    def assign_command(rollout_issue_url)
      rollout_issue = get_rollout_issue(rollout_issue_url)
      return unless rollout_issue

      "/assign #{assignees(rollout_issue)}"
    end

    def assignees(rollout_issue)
      rollout_issue[:assignees].map { |assignee| "@#{assignee[:username]}" }.join(' ')
    end

    def get_rollout_issue(rollout_issue_url)
      matches = ROLLOUT_ISSUE_URL_REGEX.match(rollout_issue_url)
      return unless matches

      response = HTTParty.get(
        "#{API_BASE_URI}/projects/#{CGI.escape(matches[:project_path])}/issues/#{matches[:issue_iid]}"
      )

      unless (200..299).cover?(response.code)
        raise Error,
          "Failed with response code: #{response.code} and body:\n#{response.body}"
      end

      JSON.parse(response.body, symbolize_names: true)
    end

    def each_feature_flag
      all_feature_flag_files.map do |f|
        yield(f, YAML.load_file(f, permitted_classes: [Symbol], symbolize_names: true))
      end
    end

    def all_feature_flag_files
      Dir.glob("{,ee/}config/feature_flags/{development,gitlab_com_derisk}/*.yml")
    end
  end
end
# rubocop:enable Gitlab/Json
# rubocop:enable Gitlab/HTTParty
