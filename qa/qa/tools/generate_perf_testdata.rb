# frozen_string_literal: true

require 'securerandom'
require_relative '../../qa'
# This script generates testdata for Performance Testing.
# Run `rake generate_perf_testdata`

module QA
  module Tools
    class GeneratePerfTestdata
      include Support::Api

      COUNT = 20
      def initialize
        raise ArgumentError, "Please provide GITLAB_ADDRESS" unless ENV['GITLAB_ADDRESS']
        raise ArgumentError, "Please provide PERSONAL_ACCESS_TOKEN" unless ENV['PERSONAL_ACCESS_TOKEN']

        @api_client = Runtime::API::Client.new(ENV['GITLAB_ADDRESS'], personal_access_token: ENV['PERSONAL_ACCESS_TOKEN'])
        @group_name = "gitlab-qa-perf-sandbox-#{SecureRandom.hex(8)}"
        @group=""
        @project_name = "my-test-project-#{SecureRandom.hex(8)}"
      end

      def run
        STDOUT.puts 'Running...'
        create_group
        create_large_projects
        create_branch
        add_new_file
        t1 = Thread.new{create_issues}
        t3 = Thread.new{create_todos}
        t5 = Thread.new{create_merge_requests}
        t1.join
        t3.join
        t5.join
        # create_heavy_merge_request
        # create_heavy_issue
        STDOUT.puts "\nDone"
      end

      private

      def create_group
        group_search_response = post Runtime::API::Request.new(@api_client, "/groups").url, "name=#{@group_name}&path=#{@group_name}"
        @group = JSON.parse(group_search_response.body)
        puts @group["web_url"]
      end

      def create_large_projects
        gid = @group["id"]
        # puts gid
        create_project_response = post Runtime::API::Request.new(@api_client, "/projects").url, "name=#{@project_name}&namespace_id=#{gid}"
        puts JSON.parse(create_project_response.body)["web_url"]
      end

      def create_issues
        create_issues_response = ""
        COUNT.times do |i|
          create_issues_response = post Runtime::API::Request.new(@api_client, "/projects/#{@group_name}%2F#{@project_name}/issues").url, "title=issue#{i}&description=desc#{i}"
        end
        puts "Created Issues"
      end

      def create_todos
        create_todos_response = ""
        COUNT.times do |i|
          create_todos_response = post Runtime::API::Request.new(@api_client, "/projects/#{@group_name}%2F#{@project_name}/issues/#{i+1}/todo").url, nil
        end
        puts "Created todos"
      end

      def create_merge_requests
        # add_new_file("master", "hello.txt")
        create_mr_response = ""
        COUNT.times do |i|
          # create_branch("branch#{i}")
          # add_new_file("branch#{i}", "hello#{i}.txt")
          create_mr_response = post Runtime::API::Request.new(@api_client, "/projects/#{@group_name}%2F#{@project_name}/merge_requests").url, "source_branch=branch#{i}&target_branch=master&title=MR#{i}"
        end
        puts "Created MRs"
      end

      def add_new_file
        COUNT.times do |i|
          add_file_response = post Runtime::API::Request.new(@api_client, "/projects/#{@group_name}%2F#{@project_name}/repository/files/hello#{i}.txt").url, "branch=branch#{i}&commit_message=\"hello\"&content=\"my new content\""
        end
        puts "Added Files"
      end

      def create_branch
        COUNT.times do |i|
          create_branch_response = post Runtime::API::Request.new(@api_client, "/projects/#{@group_name}%2F#{@project_name}/repository/branches").url, "branch=branch#{i}&ref=master"
        end
        puts "Created branches"
      end

    end
  end
end
