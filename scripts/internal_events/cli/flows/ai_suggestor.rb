# frozen_string_literal: true

require_relative '../helpers'
require_relative '../text/ai_suggestor'
require 'net/http'
require 'uri'
require 'json'
require 'yaml'

# Entrypoint for AI-powered instrumentation suggestions based on merge request analysis
module InternalEventsCli
  module Flows
    class AiSuggestor
      include Helpers
      include Text::AiSuggestor

      STEPS = [
        'Select input',
        'Analyze code',
        'Review suggestions',
        'Implement suggestions'
      ].freeze

      GITLAB_URL = 'https://gitlab.com'

      # Struct to hold a code block for implementation
      CodeBlock = Struct.new(:language, :code, :title, keyword_init: true)

      # Struct to hold a suggestion with all its details
      Suggestion = Struct.new(
        :id,
        :title,
        :file,
        :line_number,
        :event_name,
        :priority,
        :reason,
        :description,
        :implementation_description,
        :code_blocks,
        :business_value,
        keyword_init: true
      )

      attr_reader :cli, :gitlab_token, :claude_api_key

      def initialize(cli)
        @cli = cli
        @gitlab_token = nil
        @claude_api_key = nil
      end

      def run
        new_page!(on_step: 'Select input', steps: STEPS)
        cli.say AI_INTRO

        input_type = cli.select("How would you like to provide code changes?", **select_opts) do |menu|
          menu.choice "Analyze Merge Request -- analyze code changes from a GitLab merge request", :mr
          menu.choice "Analyze Local Changes -- analyze uncommitted changes in your working directory", :local
        end

        case input_type
        when :mr
          analyze_mr_workflow
        when :local
          analyze_local_changes_workflow
        end
      end

      def analyze_local_changes_workflow
        new_page!(on_step: 'Analyze code', steps: STEPS)
        cli.say format_info("LOCAL CHANGES ANALYSIS")
        cli.say "Analyzing uncommitted changes in your working directory..."

        # Get git diff
        begin
          diff_output = `git diff`

          if diff_output.empty?
            cli.say format_warning("No local changes detected. Make some changes and try again.")
            return
          end

          # Parse git diff to extract changes
          changes = parse_git_diff(diff_output)

          if changes.empty?
            cli.say format_warning("No relevant code changes found in your local changes.")
            return
          end

          # Collect Claude API key
          @claude_api_key = cli.ask("Enter your Claude API key:", **input_opts.merge(echo: false)) do |q|
            q.required true
          end

          # Analyze with Claude
          suggestions = analyze_local_diff_with_claude(changes)

          if suggestions.empty?
            cli.say format_warning("No instrumentation opportunities detected in your local changes.")
            return
          end

          # Display and implement suggestions
          display_and_implement_suggestions(suggestions)

        rescue StandardError => e
          cli.say format_error("Error analyzing local changes: #{e.message}")
        end
      end

      def parse_git_diff(diff_output)
        changes = []
        current_file = nil
        current_diff = ""

        diff_output.each_line do |line|
          if line.start_with?('diff --git')
            # Save previous file if it exists
            if current_file && !current_diff.empty?
              changes << {
                'new_path' => current_file,
                'old_path' => current_file,
                'new_file' => false,
                'deleted_file' => false,
                'diff' => current_diff,
                'full_content' => extract_content_from_diff(current_diff)
              }
            end

            # Parse new file path
            match = line.match(%r{diff --git a/(.*) b/(.*)})
            current_file = match ? match[2] : nil
            current_diff = line
          elsif current_file
            current_diff += line
          end
        end

        # Add the last file
        if current_file && !current_diff.empty?
          changes << {
            'new_path' => current_file,
            'old_path' => current_file,
            'new_file' => false,
            'deleted_file' => false,
            'diff' => current_diff,
            'full_content' => extract_content_from_diff(current_diff)
          }
        end

        # Filter relevant files
        filter_relevant_changes(changes)
      end

      def analyze_local_diff_with_claude(changes)
        cli.say "Analyzing #{changes.length} files for instrumentation opportunities..."

        # Build a simplified prompt for local changes
        prompt = build_local_analysis_prompt(changes)

        # Call Claude API
        call_claude_api(prompt)
      end

      def build_local_analysis_prompt(changes)
        # Make the file diffs more compact
        files_diff = changes.map do |change|
          file_section = <<~TEXT
      **File:** `#{change['new_path']}`

      ```diff
      #{change['diff']}
      ```
          TEXT

          # Include full content extracted from diff
          if change['full_content'] && !change['full_content'].empty?
            file_section += <<~TEXT

        **File Content:**
        ```
        #{change['full_content']}
        ```
            TEXT
          end

          file_section
        end.join("\n---\n")

        <<~PROMPT
    You are analyzing local code changes for instrumentation opportunities in a GitLab codebase.

    **ANALYSIS RULES:**
    1. Look for NEW user-facing functionality (Vue components, buttons, toggles, form submissions)
    2. Look for NEW controller methods or API endpoints
    3. Look for NEW GraphQL mutations or resolvers
    4. Be liberal - suggest tracking for any meaningful user interaction
    5. Skip only if: clearly a test file, already has tracking, or purely utility code

    **CRITICAL: You must respond with valid JSON only. No markdown, no explanations, just JSON.**

    **OUTPUT FORMAT:**
    Respond with JSON in this exact structure:
    {
      "suggestions": [
        {
          "id": 1,
          "title": "Example Suggestion",
          "file": "path/to/file.rb",
          "lineNumber": 64,
          "eventName": "example_event_name",
          "priority": "high",
          "reason": "IMPORTANT - Provide a detailed explanation of why this tracking is needed. Explain how this event represents key user behavior that provides valuable insights.",
          "description": "Brief description of what to track",
          "implementation": {
            "description": "Brief implementation description",
            "codeBlocks": [
              {
                "language": "ruby",
                "title": "Implementation Code",
                "code": "sample code here"
              },
              {
                "language": "yaml",
                "title": "Event Definition",
                "code": "sample yaml here"
              }
            ]
          },
          "businessValue": "IMPORTANT - Explain the specific business questions this tracking will answer. What decisions will it inform? How will product managers use this data? How does it impact understanding of user behavior and product development?"
        }
      ]
    }

    **PRIORITY LEVELS:**
    - "high": Critical user actions, core new features, important business metrics
    - "medium": Useful interactions, performance tracking, moderate importance
    - "low": Nice-to-have tracking, edge cases, minor interactions

    **IMPORTANT:**
    - Each suggestion must have DETAILED business value and reasoning sections
    - Explain specifically how the data will be used by product teams
    - Identify what questions the tracking will answer
    - Describe how the tracking connects to user experience and product goals
    - Include both frontend tracking code AND event definition YAML
    - Use proper GitLab Internal Events tracking patterns

    **FILE CHANGES:**
    #{files_diff}

    Analyze these local changes and respond with JSON only:
        PROMPT
      end

      def analyze_mr_workflow
        mr_url = prompt_for_mr_url

        # Extract project and MR ID from URL
        project_id, mr_iid = parse_gitlab_url(mr_url)
        if project_id.nil? || mr_iid.nil?
          cli.say format_error("Could not parse merge request URL. Please check the format.")
          return
        end

        # Collect API keys
        collect_api_keys

        # Analyze the merge request
        suggestions = analyze_merge_request(project_id, mr_iid)

        if suggestions.empty?
          cli.say format_warning("No instrumentation opportunities detected in the merge request.")
          return
        end

        # Display and implement suggestions
        display_and_implement_suggestions(suggestions)
      end

      private

      def prompt_for_mr_url
        cli.say format_info("MERGE REQUEST ANALYSIS")
        cli.say MR_URL_HELP

        cli.ask("Enter the merge request URL:", **input_opts) do |q|
          q.required true
          q.validate ->(input) { input.include?('merge_requests/') }
          q.messages[:valid?] = "Please enter a valid merge request URL"
        end
      end

      def parse_gitlab_url(url)
        match = url.match(%r{gitlab\.com/([^/]+/[^/]+)/-/merge_requests/(\d+)})
        return [nil, nil] unless match

        [match[1], match[2].to_i]
      end

      def collect_api_keys
        # Collect GitLab token
        @gitlab_token = cli.ask("Enter your GitLab personal access token:", **input_opts.merge(echo: false)) do |q|
          q.required true
        end

        # Collect Claude API key
        @claude_api_key = cli.ask("Enter your Claude API key:", **input_opts.merge(echo: false)) do |q|
          q.required true
        end
      end

      def analyze_merge_request(project_id, mr_iid)
        new_page!(on_step: 'Analyze code', steps: STEPS)
        cli.say format_info("ANALYZING MERGE REQUEST")
        cli.say "Project: #{project_id}"
        cli.say "Merge Request: #{mr_iid}"

        begin
          # Step 1: Get MR details
          mr_data = get_mr_details(project_id, mr_iid)

          # Step 2: Get project details
          project_data = get_project_details(project_id)

          # Step 3: Get MR changes
          changes = get_mr_changes(project_id, mr_iid)

          # Step 4: Filter relevant changes
          relevant_changes = filter_relevant_changes(changes)

          if relevant_changes.empty?
            cli.say format_warning("No relevant code changes found in this merge request.")
            return []
          end

          # Step 5: Enrich with file content
          enriched_changes = enrich_changes_with_context(project_id, relevant_changes, mr_data)

          # Step 6: Analyze with Claude
          analyze_with_claude(enriched_changes, mr_data, project_data)

        rescue StandardError => e
          cli.say format_error("Error analyzing merge request: #{e.message}")
          []
        end
      end

      def get_mr_details(project_id, mr_iid)
        cli.say "Fetching merge request details..."

        uri = URI.parse("#{GITLAB_URL}/api/v4/projects/#{URI.encode_www_form_component(project_id)}/merge_requests/#{mr_iid}")
        response = make_gitlab_api_request(uri)

        if response.code == '404'
          raise MR_NOT_FOUND_ERROR
        elsif response.code != '200'
          raise "Failed to fetch MR details: #{response.message} (#{response.code})"
        end

        JSON.parse(response.body)
      end

      def get_project_details(project_id)
        cli.say "Fetching project details..."

        uri = URI.parse("#{GITLAB_URL}/api/v4/projects/#{URI.encode_www_form_component(project_id)}")
        response = make_gitlab_api_request(uri)

        raise "Failed to fetch project details: #{response.message} (#{response.code})" if response.code != '200'

        JSON.parse(response.body)
      end

      def get_mr_changes(project_id, mr_iid)
        cli.say "Fetching merge request changes..."

        uri = URI.parse("#{GITLAB_URL}/api/v4/projects/#{URI.encode_www_form_component(project_id)}/merge_requests/#{mr_iid}/changes")
        response = make_gitlab_api_request(uri)

        raise "Failed to fetch MR changes: #{response.message} (#{response.code})" if response.code != '200'

        data = JSON.parse(response.body)
        data['changes'] || []
      end

      def make_gitlab_api_request(uri)
        request = Net::HTTP::Get.new(uri)
        request['PRIVATE-TOKEN'] = @gitlab_token

        response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
          http.request(request)
        end

        raise GITLAB_TOKEN_ERROR if response.code == '401' || response.code == '403'

        response
      end

      def filter_relevant_changes(changes)
        cli.say "Filtering relevant files..."

        changes.select do |change|
          file_path = change['new_path'] || change['old_path']

          # Skip deleted files
          next false if change['deleted_file']

          # Include relevant file types
          relevant_patterns = [
            /\.rb$/,  # Ruby files
            /\.vue$/, # Vue components
            /\.js$/,  # JavaScript files
            /\.ts$/,  # TypeScript files
            /\.haml$/, # Haml templates
            /\.erb$/   # ERB templates
          ]

          # Skip test and spec files
          skip_patterns = [
            %r{spec/},
            %r{test/},
            /_spec\.rb$/,
            /_test\.(js|ts)$/,
            /\.md$/,
            %r{config/locales/},
            /\.scss$/,
            /\.css$/
          ]

          relevant_patterns.any? { |pattern| pattern =~ file_path } &&
            !skip_patterns.any? { |pattern| pattern =~ file_path }
        end
      end

      def enrich_changes_with_context(project_id, changes, mr_data)
        cli.say "Enriching changes with file content..."

        enriched_changes = []

        changes.each do |change|
          file_content = ''
          file_found = false

          # Skip if file was deleted
          next if change['deleted_file']

          # Try to get file content if it's not a new file
          if !change['new_file'] && change['new_path']
            # Try using the source commit SHA
            if mr_data['diff_refs'] && mr_data['diff_refs']['head_sha']
              begin
                file_content = get_file_content(project_id, change['new_path'], mr_data['diff_refs']['head_sha'])
                file_found = true
                cli.say "  ✓ Found content for #{change['new_path']}"
              rescue StandardError => e
                # Continue to next strategy
              end
            end

            # Try using source branch if commit SHA didn't work
            if !file_found && mr_data['source_branch']
              begin
                file_content = get_file_content(project_id, change['new_path'], mr_data['source_branch'])
                file_found = true
                cli.say "  ✓ Found content for #{change['new_path']}"
              rescue StandardError => e
                # Continue to next strategy
              end
            end
          end

          # For new files, try to extract content from diff
          if !file_found && change['new_file']
            file_content = extract_content_from_diff(change['diff'])
            unless file_content.empty?
              file_found = true
              cli.say "  ✓ Extracted content from diff for #{change['new_path']}"
            end
          end

          enriched_changes << {
            'new_path' => change['new_path'],
            'old_path' => change['old_path'],
            'new_file' => change['new_file'],
            'deleted_file' => change['deleted_file'],
            'diff' => change['diff'],
            'full_content' => file_content,
            'content_found' => file_found
          }
        end

        enriched_changes
      end

      def get_file_content(project_id, path, ref)
        uri = URI.parse("#{GITLAB_URL}/api/v4/projects/#{URI.encode_www_form_component(project_id)}/repository/files/#{URI.encode_www_form_component(path)}/raw?ref=#{URI.encode_www_form_component(ref)}")
        response = make_gitlab_api_request(uri)

        raise "Failed to fetch file content" if response.code != '200'

        response.body
      end

      def extract_content_from_diff(diff)
        return '' unless diff

        lines = diff.split("\n")
        content_lines = []

        lines.each do |line|
          content_lines << line[1..-1] if line.start_with?('+') && !line.start_with?('+++')
        end

        content_lines.join("\n")
      end

      def analyze_with_claude(changes, mr_data, project_data)
        cli.say "Analyzing code with Claude AI..."

        prompt = build_analysis_prompt(changes, mr_data, project_data)

        begin
          response = call_claude_api(prompt)

          if response.empty?
            cli.say format_warning("No suggestions were generated by the AI.")
            return []
          end

          cli.say "  ✓ Analysis complete"
          response
        rescue StandardError => e
          cli.say format_error("Error calling Claude API: #{e.message}")
          []
        end
      end

      def build_analysis_prompt(changes, mr_data, project_data)
        # Limit the number of files to analyze if there are too many
        if changes.length > 10
          cli.say format_warning("Limiting analysis to 10 most relevant files to avoid API limits...")
          changes = changes.first(10)
        end

        # Make the file diffs more compact
        files_diff = changes.map do |change|
          file_section = <<~TEXT
      **File:** `#{change['new_path'] || change['old_path']}`
      **Change Type:** #{change['new_file'] ? 'New File' : 'Modified'}

      ```diff
      #{change['diff']}
      ```
          TEXT

          # Only include full content for smaller files
          if change['full_content'] && change['content_found'] && change['full_content'].length < 1000
            file_section += <<~TEXT

        **File Content:**
        ```
        #{change['full_content']}
        ```
            TEXT
          end

          file_section
        end.join("\n---\n")

        <<~PROMPT
    You are analyzing a GitLab merge request for instrumentation opportunities.

    **MERGE REQUEST:**
    - Title: #{mr_data['title']}
    - Author: #{mr_data['author']['username']}

    **PROJECT:** #{project_data['path_with_namespace']}

    **ANALYSIS RULES:**
    1. Look for NEW user-facing functionality (Vue components, buttons, toggles, form submissions)
    2. Look for NEW controller methods or API endpoints
    3. Look for NEW GraphQL mutations or resolvers
    4. Be liberal - suggest tracking for any meaningful user interaction
    5. Skip only if: clearly a test file, already has tracking, or purely utility code

    **CRITICAL: You must respond with valid JSON only. No markdown, no explanations, just JSON.**

    **OUTPUT FORMAT:**
    Respond with JSON in this exact structure:
    {
      "suggestions": [
        {
          "id": 1,
          "title": "Example Suggestion",
          "file": "path/to/file.rb",
          "lineNumber": 64,
          "eventName": "example_event_name",
          "priority": "high",
          "reason": "Brief reason for tracking",
          "description": "Brief description of what to track",
          "implementation": {
            "description": "Brief implementation description",
            "codeBlocks": [
              {
                "language": "ruby",
                "title": "Implementation Code",
                "code": "sample code here"
              },
              {
                "language": "yaml",
                "title": "Event Definition",
                "code": "sample yaml here"
              }
            ]
          },
          "businessValue": "Brief business value"
        }
      ]
    }

    **FILE CHANGES:**
    #{files_diff}

    Analyze this MR titled "#{mr_data['title']}" and respond with JSON only:
        PROMPT
      end

      def call_claude_api(prompt)
        uri = URI.parse('https://api.anthropic.com/v1/messages')
        request = Net::HTTP::Post.new(uri)
        request['Content-Type'] = 'application/json'
        request['x-api-key'] = @claude_api_key
        request['anthropic-version'] = '2023-06-01'

        # Check if prompt is too large and trim if necessary
        if prompt.bytesize > 100000 # Arbitrary threshold, adjust as needed
          cli.say format_warning("Prompt is very large, trimming to avoid API limits...")
          # Trim the prompt to a safer size
          prompt = prompt[0, 90000] + "\n\n[Content truncated due to size limits]"
        end

        request.body = JSON.generate({
          model: 'claude-sonnet-4-20250514',
          max_tokens: 8000,
          temperature: 0.1,
          messages: [
            {
              role: 'user',
              content: prompt
            }
          ]
        })

        cli.say "Making API request to Claude..."

        begin
          response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
            http.request(request)
          end

          if response.code == '401' || response.code == '403'
            raise API_KEY_ERROR
          elsif response.code != '200'
            # Add more detailed error information
            error_body = begin
              JSON.parse(response.body)
            rescue StandardError
              { "error" => response.body }
            end
            error_message = begin
              error_body["error"]["message"]
            rescue StandardError
              "Unknown error"
            end

            cli.say format_error("Full API error: #{error_message}")
            raise "API error: #{response.message} (#{response.code})"
          end

          result = JSON.parse(response.body)
          response_text = result['content'][0]['text']

          # Parse the response to extract suggestions
          parse_suggestions(response_text)
        rescue JSON::ParserError => e
          cli.say format_error("Failed to parse Claude API response: #{e.message}")
          []
        rescue StandardError => e
          cli.say format_error("Claude API request failed: #{e.message}")
          []
        end
      end

      def parse_suggestions(claude_response)
        # Clean the response in case Claude includes markdown formatting
        clean_response = claude_response.strip

        # Remove potential markdown code blocks
        if clean_response.start_with?('```json')
          clean_response = clean_response
            .sub(/^```json\s*/, '')
            .sub(/\s*```$/, '')
        elsif clean_response.start_with?('```')
          clean_response = clean_response
            .sub(/^```\s*/, '')
            .sub(/\s*```$/, '')
        end

        begin
          parsed = JSON.parse(clean_response)

          if parsed && parsed['suggestions'] && parsed['suggestions'].is_a?(Array)
            parsed['suggestions'].map.with_index do |suggestion, index|
              # Convert code blocks
              code_blocks = []
              if suggestion['implementation'] && suggestion['implementation']['codeBlocks']
                code_blocks = suggestion['implementation']['codeBlocks'].map do |block|
                  CodeBlock.new(
                    language: block['language'],
                    code: block['code'],
                    title: block['title']
                  )
                end
              end

              # Create suggestion object
              Suggestion.new(
                id: suggestion['id'] || (index + 1),
                title: suggestion['title'] || 'Instrumentation Suggestion',
                file: suggestion['file'] || 'Unknown file',
                line_number: suggestion['lineNumber'] || 1,
                event_name: suggestion['eventName'] || 'unknown_event',
                priority: suggestion['priority'] || 'medium',
                reason: suggestion['reason'] || 'No reason provided',
                description: suggestion['description'] || 'No description provided',
                implementation_description: suggestion['implementation'] ? suggestion['implementation']['description'] : 'No implementation details provided',
                code_blocks: code_blocks,
                business_value: suggestion['businessValue'] || 'No business value specified'
              )
            end
          else
            []
          end
        rescue StandardError => e
          cli.say format_error("Failed to parse Claude response as JSON: #{e.message}")
          []
        end
      end

      def display_and_implement_suggestions(suggestions)
        new_page!(on_step: 'Review suggestions', steps: STEPS)

        cli.say format_info("INSTRUMENTATION SUGGESTIONS")
        cli.say SUGGESTIONS_INTRO

        suggestions.each_with_index do |suggestion, index|
          # Fix the format_subheader call by checking how it's used elsewhere in the codebase
          # Typically it needs a title, subtitle, current_step, and total_steps
          cli.say "\n#{format_info("SUGGESTION #{index + 1}: #{suggestion.title}")}"

          # Display suggestion details
          cli.say "#{format_info('File:')} #{suggestion.file}"
          cli.say "#{format_info('Line:')} #{suggestion.line_number}"
          cli.say "#{format_info('Event Name:')} #{suggestion.event_name}"
          cli.say "#{format_info('Priority:')} #{suggestion.priority.upcase}"
          cli.say "#{format_info('Description:')} #{suggestion.description}"
          cli.say "#{format_info('Reason:')} #{suggestion.reason}"
          cli.say "#{format_info('Business Value:')} #{suggestion.business_value}"

          cli.say "\n#{'-' * 80}\n" if index < suggestions.length - 1
        end

        # Prompt for implementation
        prompt_for_implementation(suggestions)
      end

      def prompt_for_implementation(suggestions)
        new_page!(on_step: 'Implement suggestions', steps: STEPS)
        cli.say format_info("IMPLEMENT SUGGESTIONS")

        suggestion_options = suggestions.map do |suggestion|
          "#{suggestion.event_name} (#{suggestion.priority.upcase}) - #{suggestion.file}"
        end

        selected_option = cli.select(
          "Which suggestion would you like to implement?",
          suggestion_options + ["None - exit to main menu"],
          **select_opts
        )

        return if selected_option == "None - exit to main menu"

        # Get the index from the selection
        selected_index = suggestion_options.index(selected_option)
        selected_suggestion = suggestions[selected_index]

        # Show implementation details
        new_page!(on_step: 'Implement suggestions', steps: STEPS)
        cli.say format_info("IMPLEMENTATION DETAILS FOR: #{selected_suggestion.event_name}")
        cli.say "#{format_info('Description:')} #{selected_suggestion.implementation_description}"

        # Show code blocks
        selected_suggestion.code_blocks.each do |code_block|
          cli.say "\n#{format_info(code_block.title || (code_block.language.upcase + ' IMPLEMENTATION'))}"
          cli.say "```#{code_block.language}"
          cli.say code_block.code
          cli.say "```"

          # For YAML blocks that are event definitions, offer to create the file
          next unless code_block.language.downcase == 'yaml' && code_block.code.include?('action:')

          if cli.yes?("Would you like to create this event definition file?", **yes_no_opts)
            create_event_from_yaml(code_block.code, selected_suggestion.event_name)
          end
        end

        # Next steps
        next_steps = cli.select("What would you like to do next?", **select_opts) do |menu|
          menu.choice "Implement another suggestion", :another
          menu.choice "Return to main menu", :exit
        end

        return unless next_steps == :another

        display_and_implement_suggestions(suggestions)
      end

      def create_event_from_yaml(yaml_content, event_name)
        # Create an event definition file from the YAML content

        # Clean up any escaped newlines
        yaml_content = yaml_content.gsub('\\n', "\n")

        # Parse the YAML
        event_data = YAML.safe_load(yaml_content)

        # Determine file path
        tiers = event_data['tiers'] || ['free']
        file_path = File.join(
          *[
            ('ee' unless tiers.include?('free')),
            'config',
            'events',
            "#{event_data['action'] || event_name}.yml"
          ].compact
        )

        # Confirm file path
        cli.say format_info("Event will be created at: #{file_path}")

        if cli.yes?("Proceed with creating the event file?", **yes_no_opts)
          # Make directory if needed
          FileUtils.mkdir_p(File.dirname(file_path))

          # Write the file
          File.write(file_path, yaml_content)
          cli.say format_success("Event definition created successfully at #{file_path}")
        end
      rescue StandardError => e
        cli.say format_error("Error creating event file: #{e.message}")
      end
    end
  end
end
