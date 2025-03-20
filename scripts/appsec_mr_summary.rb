# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

# rubocop:disable Layout/LineLength -- we need to construct the URLs

class AppsecMrSummary
  ALLOWED_PROJECT_DIRS = %w[/builds/gitlab-org/gitlab].freeze
  ALLOWED_API_URLS = %w[https://gitlab.com/api/graphql].freeze

  GRAPHQL_API_URL = ENV['CI_API_GRAPHQL_URL'].freeze
  MASTER_BRANCH_NAME = "master"
  PROJECT_ID = ENV['CI_PROJECT_ID'].freeze

  def initialize(source_branch = (ENV['CI_MERGE_REQUEST_SOURCE_BRANCH_NAME']).to_s, target_branch = (ENV['CI_MERGE_REQUEST_TARGET_BRANCH_NAME']).to_s)
    @source_branch = source_branch
    @target_branch = target_branch
  end

  def execute
    perform_allowlist_check
    ensure_master_target_branch
    generate_mr_summary(@source_branch, @target_branch, PROJECT_ID)

  rescue StandardError => e
    puts "An error occurred: #{e.message}"

    exit 0
  end

  def perform_allowlist_check
    # Validate CI_PROJECT_DIR and CI_API_V4_URL against the
    # allowlist to protect against pipeline attacks

    unless ALLOWED_PROJECT_DIRS.include?(ENV['CI_PROJECT_DIR'])
      puts "Error: CI_PROJECT_DIR '#{ENV['CI_PROJECT_DIR']}' is not allowed."
      exit 1
    end

    return if ALLOWED_API_URLS.include?(ENV['CI_API_GRAPHQL_URL'])

    puts "Error: CI_API_V4_URL '#{ENV['CI_API_V4_URL']}' is not allowed."
    exit 1
  end

  def ensure_master_target_branch
    # Validate that the target branch is MASTER
    return if @target_branch == MASTER_BRANCH_NAME

    puts "Target branch is not master. Skipping MR summary."
    exit 0
  end

  def generate_mr_summary(source_branch, target_branch, project_id)
    url = URI(GRAPHQL_API_URL)

    body = {
      operationName: "AiAction",
      variables: {
        input: {
          summarizeNewMergeRequest: {
            resourceId: "gid://gitlab/Project/#{project_id}",
            sourceProjectId: project_id.to_s,
            sourceBranch: source_branch,
            targetBranch: target_branch
          }
        }
      },
      query: <<~GRAPHQL
      mutation AiAction($input: AiActionInput!) {
        aiAction(input: $input) {
          requestId
          errors
          __typename
        }
      }
      GRAPHQL
    }

    headers = {
      'Content-Type' => 'application/json'
    }

    http = Net::HTTP.new(url.host, url.port)
    http.use_ssl = true

    request = Net::HTTP::Post.new(url, headers)
    request.body = body.to_json

    response = http.request(request)
    puts response.body
  end
end

SemgrepResultProcessor.new.execute if $PROGRAM_NAME == __FILE__

# rubocop:enable Layout/LineLength
