# frozen_string_literal: true

require 'fast_spec_helper'
require 'webmock/rspec'
require_relative '../../scripts/semgrep_result_processor'

RSpec.describe SemgrepResultProcessor, feature_category: :tooling do
  let(:report_file) { 'spec/fixtures/scripts/gl-sast-report.json' }

  let(:processor) { described_class.new(report_file) }

  before do
    stub_env('CI_PROJECT_DIR', '/tmp/project_dir')
    stub_env('CI_API_V4_URL', 'https://gitlab.com/api/v4')
    stub_env('CI_MERGE_REQUEST_PROJECT_ID', '1234')
    stub_env('CI_MERGE_REQUEST_IID', '1234')
    stub_env('CUSTOM_SAST_RULES_BOT_PAT', 'gl-pat-123')
    stub_env('BOT_USER_ID', '21564538')
    stub_request(:any, /gitlab.com/).to_return(status: 400)
  end

  describe '#execute' do
    around do |example|
      example.run
    rescue SystemExit
    end

    it 'raises an error and prints the error message' do
      allow(processor).to receive(:perform_allowlist_check).and_raise(StandardError, 'Error message here')

      expect { processor.execute }.to raise_error(SystemExit)
    end
  end

  describe '#perform_allowlist_check' do
    let(:original_env) { ENV.to_hash }

    around do |example|
      example.run
    rescue SystemExit
    end

    before do
      stub_env('CI_PROJECT_DIR', '/tmp/not_allowlisted')
    end

    it 'exits on non allowlisted project dir' do
      expect(processor.perform_allowlist_check).to raise_error(SystemExit)
    end
  end

  describe '#filter_duplicate_findings' do
    let(:existing_comments) do
      [
        { "body" => "<!-- abc123 --> Some comment " },
        { "body" => "<!-- def456 --> Another comment " },
        { "body" => "<!-- ghi789 --> Yet another comment " }
      ]
    end

    let(:fingerprint_messages) do
      {
        "abc123" => "Duplicate finding 1",
        "def456" => "Duplicate finding 2",
        "new123" => "New finding 1",
        "new456" => "New finding 2"
      }
    end

    before do
      allow(processor).to receive(:get_existing_comments).and_return(existing_comments)
    end

    it 'filters out findings with fingerprints that are already in existing comments' do
      result = processor.filter_duplicate_findings(fingerprint_messages)

      expect(result).to eq({
        "new123" => "New finding 1",
        "new456" => "New finding 2"
      })
    end

    it 'returns all findings if no fingerprints exist in comments' do
      allow(processor).to receive(:get_existing_comments).and_return([])

      result = processor.filter_duplicate_findings(fingerprint_messages)

      expect(result).to eq(fingerprint_messages)
    end

    it 'returns an empty hash if all fingerprints are already in comments' do
      allow(processor).to receive(:get_existing_comments).and_return([
        { "body" => "<!-- abc123 --> Some comment" },
        { "body" => "<!-- def456 --> Another comment" },
        { "body" => "<!-- new123 --> Yet another comment" },
        { "body" => "<!-- new456 --> Another existing comment" }
      ])

      result = processor.filter_duplicate_findings(fingerprint_messages)

      expect(result).to eq({})
    end
  end

  describe '#get_sast_results' do
    let(:sast_data) do
      {
        "results" => [
          {
            "extra" => { "fingerprint" => "abc123_0", "message" => "Potential SQL Injection" },
            "path" => "app/controllers/users_controller.rb",
            "start" => { "line" => 42 }
          },
          {
            "extra" => { "fingerprint" => "def456_1", "message" => "Cross-Site Scripting vulnerability" },
            "path" => "app/views/users/show.html.erb",
            "start" => { "line" => 101 }
          }
        ]
      }
    end

    let(:empty_sast_data) do
      { "results" => [] }
    end

    before do
      allow(File).to receive(:read).with(processor.instance_variable_get(:@artifact_relative_path))
                                   .and_return(sast_data.to_json)
    end

    it 'returns a hash with fingerprints without version suffixes and finding details as values' do
      result = processor.get_sast_results

      expected_result = {
        "abc123" => { path: "app/controllers/users_controller.rb", line: 42, message: "Potential SQL Injection" },
        "def456" => { path: "app/views/users/show.html.erb", line: 101, message: "Cross-Site Scripting vulnerability" }
      }

      expect(result).to eq(expected_result)
    end

    it 'exits the program with a message if no findings are present' do
      allow(File).to receive(:read).and_return(empty_sast_data.to_json)
      expect { processor.get_sast_results }.to output(/No findings\./).to_stdout.and raise_error(SystemExit)
    end
  end

  describe '#create_inline_comments' do
    around do |example|
      example.run
    rescue SystemExit
    end

    it 'handles failed comment post' do
      allow(Net::HTTP).to receive(:post).and_return(Net::HTTPBadRequest.new(nil, 400, 'Bad Request'))

      path_line_message_dict = {
        'file1.rb' => [{ line: 10, message: 'Error message 1' }],
        'file2.rb' => [{ line: 20, message: 'Error message 2' }]
      }

      expect { processor.create_inline_comments(path_line_message_dict) }.to raise_error(SystemExit)
    end
  end

  describe '#get_existing_comments' do
    around do |example|
      example.run
    rescue SystemExit
    end

    it 'handles error response' do
      http_double = instance_double(Net::HTTP)
      allow(http_double).to receive(:start).and_return(Net::HTTPBadRequest.new(nil, 400, 'Bad Request'))

      expect { processor.send(:get_existing_comments) }.to raise_error(SystemExit)
    end
  end

  describe '#populate_commits_from_versions' do
    around do |example|
      example.run
    rescue SystemExit
    end

    it 'handles error response' do
      http_double = instance_double(Net::HTTP)
      allow(http_double).to receive(:start).and_return(Net::HTTPBadRequest.new(nil, 400, 'Bad Request'))

      expect { processor.send(:populate_commits_from_versions) }.to raise_error(SystemExit)
    end
  end

  describe '#post_comment' do
    around do |example|
      example.run
    rescue SystemExit
    end

    it 'handles error response' do
      allow(Net::HTTP).to receive(:post).and_return(Net::HTTPBadRequest.new(nil, 400, 'Bad Request'))

      expect { processor.send(:post_comment, 'Example comment') }.to raise_error(SystemExit)
    end
  end
end
