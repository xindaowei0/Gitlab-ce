# frozen_string_literal: true

namespace :gitlab do
  namespace :duo_workflows do
    desc "GitLab | Duo Workflows | Populate fake workflow data"
    task :populate, [:total_count, :current_user_count, :user_id, :project_path] => :environment do |_t, args|
      # Parse and validate arguments with better defaults
      total_count = parse_positive_integer(args.total_count, default: 50, name: 'total_count')

      # Default current_user_count to min(total_count, 24) but at least 1
      default_current_user_count = [[total_count, 24].min, 1].max
      current_user_count = parse_positive_integer(args.current_user_count, default: default_current_user_count, name: 'current_user_count')

      # Get the user to assign workflows to
      target_user = resolve_target_user(args.user_id)

      # Get the target project
      target_project = resolve_target_project(args.project_path)

      # Validate arguments
      if current_user_count > total_count
        puts Rainbow("Error: current_user_count (#{current_user_count}) cannot be greater than total_count (#{total_count})").red
        puts "Usage: rake gitlab:duo_workflows:populate[total_count,current_user_count,user_id,project_path]"
        puts "  total_count: Total workflows to create (default: 50)"
        puts "  current_user_count: Workflows for target user (default: min(total_count, 24))"
        puts "  user_id: User ID or email (default: first available user)"
        puts "  project_path: Project path like 'gitlab-org/gitlab' (default: gitlab-org/gitlab-test)"
        exit 1
      end

      puts "Creating #{total_count} fake Ai::DuoWorkflows::Workflow entities..."
      puts "#{current_user_count} will be assigned to user: #{target_user.username} (#{target_user.email})"
      puts "All workflows will be assigned to project: #{target_project.full_path}"

      # Sample goals for workflows
      sample_goals = [
        "Create a new user authentication system",
        "Implement API rate limiting",
        "Add database migration for user preferences",
        "Fix memory leak in background jobs",
        "Optimize database queries for dashboard",
        "Add unit tests for payment processing",
        "Implement OAuth2 integration",
        "Create automated deployment pipeline",
        "Add logging and monitoring",
        "Refactor legacy code modules",
        "Implement caching layer",
        "Add email notification system",
        "Create admin dashboard",
        "Fix security vulnerabilities",
        "Add mobile API endpoints",
        "Implement search functionality",
        "Add data export feature",
        "Create backup and restore system",
        "Implement real-time notifications",
        "Add multi-language support",
        "Optimize frontend performance",
        "Add GraphQL API endpoints",
        "Implement file upload system",
        "Create user onboarding flow",
        "Add two-factor authentication",
        "Implement role-based permissions",
        "Create reporting dashboard",
        "Add webhook integration",
        "Implement data validation",
        "Create API documentation"
      ]

      # Sample workflow definitions
      workflow_definitions = ['software_development', 'chat']

      # Sample statuses (using the state machine values)
      statuses = [0, 1, 2, 3, 4, 5, 6, 7, 8] # created, running, paused, finished, failed, stopped, input_required, plan_approval_required, tool_call_approval_required

      # Get some existing users for associations
      users = User.limit(10).pluck(:id)

      if users.empty?
        puts Rainbow("Warning: No users found. Creating a test user...").yellow
        user = User.create!(
          email: "test-workflow-user@example.com",
          username: "workflow-test-user",
          name: "Workflow Test User",
          password: "password123",
          password_confirmation: "password123"
        )
        users = [user.id]
      end

      workflows_created = 0
      errors = []

      total_count.times do |i|
        begin
          # Random agent privileges (using the constants from the model)
          available_privileges = [
            Ai::DuoWorkflows::Workflow::AgentPrivileges::READ_WRITE_FILES,
            Ai::DuoWorkflows::Workflow::AgentPrivileges::READ_ONLY_GITLAB,
            Ai::DuoWorkflows::Workflow::AgentPrivileges::READ_WRITE_GITLAB,
            Ai::DuoWorkflows::Workflow::AgentPrivileges::RUN_COMMANDS,
            Ai::DuoWorkflows::Workflow::AgentPrivileges::USE_GIT
          ]

          # Select 2-4 random privileges
          agent_privileges = available_privileges.sample(rand(2..4))

          # Pre-approved privileges should be a subset of agent privileges
          pre_approved_privileges = agent_privileges.sample(rand(1..agent_privileges.length))

          # Determine user_id: use target user for first current_user_count workflows
          user_id = if i < current_user_count
                      target_user.id
                    else
                      users.sample
                    end

          workflow = Ai::DuoWorkflows::Workflow.create!(
            user_id: user_id,
            project_id: target_project.id,
            goal: "#{sample_goals.sample} (Workflow ##{i + 1})",
            status: statuses.sample,
            workflow_definition: workflow_definitions.sample,
            agent_privileges: agent_privileges,
            pre_approved_agent_privileges: pre_approved_privileges,
            allow_agent_to_request_user: [true, false].sample
          )

          workflows_created += 1
          print "." if (i + 1) % 10 == 0

        rescue => e
          errors << "Error creating workflow #{i + 1}: #{e.message}"
        end
      end

      puts "\n\nSuccessfully created #{workflows_created} Ai::DuoWorkflows::Workflow entities!"
      puts "#{current_user_count} workflows assigned to target user (#{target_user.username})"
      puts "#{workflows_created - current_user_count} workflows assigned to other users"
      puts "Total workflows in database: #{Ai::DuoWorkflows::Workflow.count}"

      if errors.any?
        puts "\nErrors encountered:"
        errors.each { |error| puts Rainbow("  - #{error}").red }
      end
    end

    private

    def parse_positive_integer(value, default:, name:)
      return default if value.blank?

      parsed = value.to_i
      if parsed <= 0
        puts Rainbow("Error: #{name} must be a positive integer, got: #{value}").red
        exit 1
      end
      parsed
    end

    def resolve_target_user(user_identifier)
      return find_user_by_identifier(user_identifier) if user_identifier.present?

      # Use first available user as fallback
      User.first.tap do |user|
        if user.nil?
          puts Rainbow("Error: No users found in database. Please create a user first.").red
          exit 1
        end
        puts Rainbow("No user specified, using first available user: #{user.username} (#{user.email})").yellow
      end
    end

    def find_user_by_identifier(identifier)
      # Try to find by ID first, then by email, then by username
      user = if identifier.to_s.match?(/\A\d+\z/)
               User.find_by(id: identifier.to_i)
             else
               User.find_by(email: identifier) || User.find_by(username: identifier)
             end

      if user.nil?
        puts Rainbow("Error: User not found with identifier: #{identifier}").red
        puts "Try using a valid user ID, email, or username."
        exit 1
      end

      user
    end

    def resolve_target_project(project_path)
      return find_project_by_path(project_path) if project_path.present?

      # Default to gitlab-org/gitlab-test
      default_path = 'gitlab-org/gitlab-test'
      project = Project.find_by_full_path(default_path)

      if project
        puts Rainbow("No project specified, using default project: #{default_path}").yellow
        project
      else
        # Fall back to first available project if default doesn't exist
        Project.first.tap do |fallback_project|
          if fallback_project.nil?
            puts Rainbow("Error: No projects found in database. Please create a project first.").red
            exit 1
          end
          puts Rainbow("Default project '#{default_path}' not found, using first available project: #{fallback_project.full_path}").yellow
        end
      end
    end

    def find_project_by_path(path)
      project = Project.find_by_full_path(path)

      if project.nil?
        puts Rainbow("Error: Project not found with path: #{path}").red
        puts "Try using a valid project path like 'gitlab-org/gitlab'."
        exit 1
      end

      project
    end
  end
end
