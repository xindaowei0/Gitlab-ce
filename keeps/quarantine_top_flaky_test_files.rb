# frozen_string_literal: true

require_relative 'helpers/gitlab_api_helper'

module Keeps
  class QuarantineTopFlakyTestFiles < ::Gitlab::Housekeeper::Keep
    TOP_FLAKY_TEST_FILES_PROJECT_ID = 77142016
    TOP_FLAKY_TEST_FILES_LABEL = 'automation:top-flaky-test-file'
    QUERY_URL = "https://gitlab.com/api/v4/projects/#{TOP_FLAKY_TEST_FILES_PROJECT_ID}/issues/?order_by=updated_at&state=opened&labels[]=#{TOP_FLAKY_TEST_FILES_LABEL}&per_page=20".freeze

    def each_identified_change
      each_top_flaky_test_file(QUERY_URL) do |flaky_test_file_issue|
        next unless valid_flaky_issue?(flaky_test_file_issue)

        change = ::Gitlab::Housekeeper::Change.new
        change.context = { flaky_test_file_issue: flaky_test_file_issue }
        change.identifiers = build_identifiers(flaky_test_file_issue)
        yield(change)
      end
    end

    def make_change!(change)
      flaky_test_file_issue = change.context[:flaky_test_file_issue]
      prepare_change(change, flaky_test_file_issue)
    end

    private

    def prepare_change(change, flaky_test_file_issue)
      filename = withdraw_filename_from_issue(flaky_test_file_issue)
      failing_tests = flaky_test_file_issue['description'].scan(/#{filename}:\d+/)

      # Handle cases when tests are in qa/qa directory
      failing_tests = failing_tests.map { |test| test.start_with?('qa/') ? "qa/#{test}" : test }

      if filename.start_with?('qa/')
        absolute_filepath = File.expand_path("../qa/#{filename}", __dir__)
        relative_file_path = "qa/#{filename}"
      else
        absolute_filepath = File.expand_path("../#{filename}", __dir__)
        relative_file_path = filename
      end

      new_file_content = update_file_content_per_test(absolute_filepath, flaky_test_file_issue, failing_tests)

      # Return to skip MR creation if we couldn't generate new_file_content
      return unless new_file_content

      File.write(absolute_filepath, new_file_content)

      ::Gitlab::Housekeeper::Shell.rubocop_autocorrect(absolute_filepath)

      construct_change(change, relative_file_path, flaky_test_file_issue)
    end

    def construct_change(change, relative_file_path, flaky_test_file_issue)
      spec_name = relative_file_path.split('/').last
      change.title = "Quarantine flaky #{spec_name}"
      change.changed_files = [relative_file_path]
      change.description = <<~MARKDOWN
        ### Summary

        The `#{relative_file_path}` test file has been identified as one of the most flaky files in our test suite.
        Hence this auto-quarantine MR is created.

        More details about the statistics for this test file can be found in the corresponding issue: #{flaky_test_file_issue['web_url']}.

        This MR quarantines the test file. Stage group that owns this tests should review, update if needed \
        and merge this MR to quarantine the test file unless the tests can be fixed in timely manner.

        ### References

        Related to #{flaky_test_file_issue['web_url']}

        ----
      MARKDOWN
      change.labels = [
        'type::maintenance',
        'maintenance::refactor',
        'quarantine',
        'quarantine::flaky'
      ].compact
      change
    end

    def build_identifiers(flaky_test_file_issue)
      filename = withdraw_filename_from_issue(flaky_test_file_issue)
      [self.class.name.demodulize, filename]
    end

    def each_top_flaky_test_file(url)
      gitlab_api_helper.query_api(url) do |flaky_test_file_issue|
        yield(flaky_test_file_issue)
      end
    end

    def gitlab_api_helper
      @gitlab_api_helper ||= ::Keeps::Helpers::GitlabApiHelper.new
    end

    def update_file_content_per_test(absolute_filepath, flaky_test_file_issue, failing_tests)
      full_file_content = File.read(absolute_filepath)
      file_lines = full_file_content.lines

      failing_tests.each do |test|
        puts "INFO: Processting test: #{test}"

        test_line = test.split(':').last.to_i - 1 # we need -1 as we use this as index in file_lines array

        if file_lines[test_line].include?("it_behaves_like") || file_lines[test_line].include?("include_examples")
          line = find_quarantine_line_for_shared_example(file_lines, test_line)
        elsif file_lines[test_line].strip.start_with?("it")
          line = find_quarantine_line_for_it_example(file_lines, test_line)
        else
          puts "WARN: Can not auto-quarantine #{test}"
        end

        next unless line

        file_lines[line].gsub!(
          " do\n",
          ",\nquarantine: { issue: '#{flaky_test_file_issue['web_url']}', type: 'flaky' } do\n"
        )

        puts "INFO: File updated to quarantine #{test}"
      end

      file_lines.join
    end

    def find_quarantine_line_for_shared_example(file_lines, test_line, check_lines: 5)
      context_line = find_test_context_line(file_lines, test_line)
      quarantine_line = context_line
      check_lines.times do
        return if file_lines[quarantine_line].include?("quarantine")
        return quarantine_line if file_lines[quarantine_line].ends_with?("do\n")

        quarantine_line += 1
      end
      puts "WARN: Can not find line to add quarantine"
      nil
    end

    def find_test_context_line(file_lines, test_line, check_lines: 50)
      check_lines.times do
        test_line -= 1
        return test_line if file_lines[test_line].strip.start_with?("context")
      end
      puts "WARN: Can not find test context line"
      nil
    end

    def find_quarantine_line_for_it_example(file_lines, test_line, check_lines: 5)
      check_lines.times do
        return if file_lines[test_line].include?("quarantine")
        return test_line if file_lines[test_line].ends_with?("do\n")

        test_line += 1
      end
      puts "WARNING: Can not find line to add quarantine"
      nil
    end

    def valid_flaky_issue?(flaky_test_file_issue)
      match = match_filename(flaky_test_file_issue)
      return false unless match

      filename = match[:filename]

      absolute_filepath = if filename.start_with?('qa/')
                            File.expand_path("../qa/#{filename}", __dir__)
                          else
                            File.expand_path("../#{filename}", __dir__)
                          end

      unless File.exist?(absolute_filepath)
        puts "#{absolute_filepath} does not exist! Skipping"
        return false
      end

      true
    end

    def withdraw_filename_from_issue(flaky_test_file_issue)
      match = match_filename(flaky_test_file_issue)
      match[:filename]
    end

    def match_filename(flaky_test_file_issue)
      # To accommodate legacy issues format we need to match in two different ways
      match = flaky_test_file_issue['description'].match(/\|\s*Spec file\s*\|\s*(?<filename>\s*.+?.rb)/m)
      match ||= flaky_test_file_issue['description'].match(/\s*\*\*File:\*\*\s*\s*`(?<filename>\s*.+?.rb)`/m)
      match
    end
  end
end
