# frozen_string_literal: true

module Gitlab
  module Orchestrator
    module Deployment
      module Configurations
        # Configuration for performing deployment setup on local kind cluster
        #
        class Kind < Base
          # @return [String] secret name for initial admin password
          ADMIN_PASSWORD_SECRET = "gitlab-initial-root-password"
          # @return [String] configmap name for pre-receive hook
          PRE_RECEIVE_HOOK_CONFIGMAP_NAME = "pre-receive-hook"
          # @return [String] pre-receive hook script used by e2e tests
          PRE_RECEIVE_HOOK = <<~'SH'
            #!/usr/bin/env bash

            if [[ $GL_PROJECT_PATH =~ 'reject-prereceive' ]]; then
              echo 'GL-HOOK-ERR: Custom error message rejecting prereceive hook for projects with GL_PROJECT_PATH matching pattern reject-prereceive'
              exit 1
            fi
          SH
          # @return [String] secret name for OAuth provider
          OAUTH_SECRET_NAME = "gitlab-oauth-github"

          # Instance of kind deployment configuration
          #
          # @param **args [Hash]
          #   @option args [String] :namespace Namespace used for deployment
          #   @option args [Boolean] :ci Run for CI environment
          #   @option args [String] :gitlab_domain Custom gitlab domain
          #   @option args [String] :admin_password Initial password for admin user
          #   @option args [String] :admin_token Initial PAT token for admin user
          #   @option args [Integer] :host_http_port HTTP port for gitlab pages
          #   @option args [Integer] :host_ssh_port SSH port for gitlab
          #   @option args [Integer] :host_registry_port Registry port for gitlab
          #   @option args [String] :resource_preset resource preset name
          def initialize(**args)
            super(**args.slice(:namespace, :ci, :gitlab_domain))

            @admin_password = args[:admin_password]
            @admin_token = args[:admin_token]
            @host_http_port = args[:host_http_port]
            @host_ssh_port = args[:host_ssh_port]
            @host_registry_port = args[:host_registry_port]
            @resource_preset = args[:resource_preset]
          end

          # Run pre-deployment setup
          #
          # @return [void]
          def run_pre_deployment_setup
            create_initial_root_password
            create_pre_receive_hook
            create_oauth_secret if oauth_enabled?
          end

          # Run post-deployment setup
          #
          # @return [void]
          def run_post_deployment_setup
            patch_registry_svc_port
            create_root_token
            setup_ai_gateway_configuration if ai_gateway_enabled?
          end

          # Helm chart values specific to kind deployment
          #
          # @return [Hash]
          def values
            {
              global: {
                shell: {
                  port: host_ssh_port
                },
                pages: {
                  port: host_http_port
                },
                registry: {
                  port: host_registry_port
                },
                initialRootPassword: {
                  secret: ADMIN_PASSWORD_SECRET
                },
                gitaly: {
                  hooks: {
                    preReceive: {
                      configmap: PRE_RECEIVE_HOOK_CONFIGMAP_NAME
                    }
                  }
                }
              },
              "nginx-ingress": {
                controller: {
                  replicaCount: 1,
                  minAavailable: 1,
                  service: {
                    type: "NodePort",
                    nodePorts: {
                      "gitlab-shell": Orchestrator::Kind::Cluster.host_port_mapping(host_ssh_port),
                      http: Orchestrator::Kind::Cluster.host_port_mapping(host_http_port),
                      registry: Orchestrator::Kind::Cluster.host_port_mapping(host_registry_port)
                    }
                  }
                }
              }
            }.deep_merge(ResourcePresets.resource_values(resource_preset))
          end

          # Gitlab url
          #
          # @return [String]
          def gitlab_url
            @gitlab_url ||= URI("http://gitlab.#{gitlab_domain}:#{host_http_port}").to_s
          end

          private

          attr_reader :admin_password,
            :admin_token,
            :host_http_port,
            :host_ssh_port,
            :host_registry_port,
            :resource_preset

          # Token seed script for root user
          #
          # @return [String]
          def admin_pat_seed
            <<~RUBY
              Gitlab::Seeder.quiet do
                User.find_by(username: 'root').tap do |user|
                  params = {
                    scopes: Gitlab::Auth.all_available_scopes.map(&:to_s),
                    name: 'seeded-api-token'
                  }

                  user.personal_access_tokens.build(params).tap do |pat|
                    pat.expires_at = 365.days.from_now
                    pat.set_token("#{admin_token}")
                    pat.organization = Organizations::Organization.default_organization
                    pat.save!
                  end
                end
              end
            RUBY
          end

          # Create initial root password
          #
          # @return [void]
          def create_initial_root_password
            log("Creating admin user initial password secret", :info)
            secret = Kubectl::Resources::Secret.new(ADMIN_PASSWORD_SECRET, "password", admin_password)
            puts mask_secrets(kubeclient.create_resource(secret), [admin_password, Base64.encode64(admin_password)])
          end

          # Create pre-receive hook
          #
          # @return [void]
          def create_pre_receive_hook
            log("Creating pre-receive hook", :info)
            configmap = Kubectl::Resources::Configmap.new(PRE_RECEIVE_HOOK_CONFIGMAP_NAME, "hook.sh", PRE_RECEIVE_HOOK)
            puts kubeclient.create_resource(configmap)
          end

          # Create admin user personal access token
          #
          # @return [void]
          def create_root_token
            log("Creating admin user personal access token", :info)
            puts mask_secrets(
              kubeclient.execute("toolbox", ["gitlab-rails", "runner", admin_pat_seed], container: "toolbox"),
              [admin_token]
            ).strip
          rescue Kubectl::Client::Error => e
            token_exists_error = "duplicate key value violates unique constraint " \
              "\"index_personal_access_tokens_on_token_digest\""
            return log("Token already exists, skipping!", :warn) if e.message.include?(token_exists_error)

            raise e
          end

          def patch_registry_svc_port
            log("Patching registry service port", :info)
            patch_data = {
              spec: {
                type: 'NodePort',
                ports: [
                  {
                    name: 'registry',
                    port: 5000,
                    targetPort: 5000,
                    protocol: 'TCP',
                    nodePort: 32495
                  }
                ]
              }
            }.to_json
            puts kubeclient.patch('svc', 'gitlab-registry', patch_data)
          end

          # Create OAuth provider secret
          #
          # @return [void]
          def create_oauth_secret
            app_id = ENV['QA_GITHUB_OAUTH_APP_ID']
            app_secret = ENV['QA_GITHUB_OAUTH_APP_SECRET']

            if app_id.nil? || app_id.empty? || app_secret.nil? || app_secret.empty?
              raise "OAuth environment variables QA_GITHUB_OAUTH_APP_ID and QA_GITHUB_OAUTH_APP_SECRET must be set"
            end

            log("Creating OAuth provider secret", :info)

            provider_config = <<~YAML
              name: 'github'
              app_id: '#{ENV['QA_GITHUB_OAUTH_APP_ID']}'
              app_secret: '#{ENV['QA_GITHUB_OAUTH_APP_SECRET']}'
            YAML

            secret = Kubectl::Resources::Secret.new(OAUTH_SECRET_NAME, "provider", provider_config)
            secrets_to_mask = [ENV['QA_GITHUB_OAUTH_APP_ID'], ENV['QA_GITHUB_OAUTH_APP_SECRET']]
            puts mask_secrets(kubeclient.create_resource(secret), secrets_to_mask)
          end

          # Check if OAuth is enabled
          #
          # @return [Boolean]
          def oauth_enabled?
            ENV['QA_RSPEC_TAGS']&.include?('oauth')
          end

          # Configure AI Gateway for local testing
          #
          # @return [void]
          def setup_ai_gateway_configuration
            log("Setting up AI Gateway configuration for testing", :info)

            # Enable network requests for AI Gateway integration
            setup_ai_gateway_permissions

            # Configure AI Gateway URL to use internal service
            configure_ai_gateway_url

            # Set up GitLab Duo licensing and service access tokens
            setup_gitlab_duo_configuration

            # Verify the configuration works
            verify_ai_gateway_connectivity
          end

          # Enable network requests for AI Gateway testing
          #
          # @return [void]
          def setup_ai_gateway_permissions
            log("Enabling network requests for AI Gateway integration", :info)

            rails_command = <<~RUBY
              setting = ApplicationSetting.current || ApplicationSetting.create!
              puts "Before - allow_local_requests: \#{setting.allow_local_requests_from_web_hooks_and_services}"
              setting.update!(allow_local_requests_from_web_hooks_and_services: true)
              puts "After - allow_local_requests: \#{setting.allow_local_requests_from_web_hooks_and_services}"
              
              # Also ensure SSL verification is disabled for self-signed certs in test environment
              puts "Configuring SSL settings for AI Gateway..."
              Gitlab::CurrentSettings.update!(allow_local_requests_from_system_hooks: true)
            RUBY

            puts kubeclient.execute("toolbox", ["gitlab-rails", "runner", rails_command], container: "toolbox")
          end

          # Configure AI Gateway URL to use internal Kubernetes service
          #
          # @return [void]
          def configure_ai_gateway_url
            log("Configuring AI Gateway URL", :info)

            ai_gateway_url = determine_ai_gateway_url

            rails_command = <<~RUBY
              Ai::Setting.instance.update_column(:ai_gateway_url, '#{ai_gateway_url}')
              puts "AI Gateway URL configured: \#{Ai::Setting.instance.ai_gateway_url}"
            RUBY

            puts kubeclient.execute("toolbox", ["gitlab-rails", "runner", rails_command], container: "toolbox")
          end

          # Verify AI Gateway connectivity
          #
          # @return [void]
          def verify_ai_gateway_connectivity
            log("Verifying AI Gateway connectivity", :info)

            rails_command = <<~RUBY
              begin
                response = Gitlab::HTTP.get(Ai::Setting.instance.ai_gateway_url + '/monitoring/healthz')
                puts "AI Gateway health check: \#{response.code}"
                if response.code == 200
                  puts "AI Gateway is accessible and responding"
                else
                  puts "AI Gateway returned unexpected status: \#{response.code}"
                end
              rescue => e
                puts "AI Gateway connection error: \#{e.message}"
                puts "This may indicate AI Gateway is not yet ready or accessible"
              end
            RUBY

            puts kubeclient.execute("toolbox", ["gitlab-rails", "runner", rails_command], container: "toolbox")
          end

          # Determine appropriate AI Gateway URL for environment
          #
          # @return [String]
          def determine_ai_gateway_url
            # Use environment variable if provided, otherwise default to internal service
            ENV.fetch('AI_GATEWAY_URL', 'http://ai-gateway.gitlab.svc.cluster.local:80')
          end

          # Check if AI Gateway configuration should be set up
          #
          # @return [Boolean]
          def ai_gateway_enabled?
            # Try to detect AI Gateway by checking if the service responds
            begin
              health_check = kubeclient.execute("toolbox", [
                "gitlab-rails", "runner",
                "response = Gitlab::HTTP.get(" \
                  "'http://ai-gateway.gitlab.svc.cluster.local:80/monitoring/healthz', " \
                  "timeout: 5); puts response.code"
              ], container: "toolbox", capture: true)

              if health_check.strip == "200"
                log("AI Gateway service detected, enabling configuration", :info)
                return true
              end
            rescue StandardError => e
              log("AI Gateway service not available: #{e.message}", :debug)
            end

            # Fallback to explicit configuration
            ENV.fetch('SETUP_AI_GATEWAY', 'false').casecmp('true').zero? ||
              ENV.fetch('ORCHESTRATOR_CONFIG_TYPE', '') == 'ai_gateway' ||
              ENV.key?('AI_GATEWAY_URL')
          end

          def setup_gitlab_duo_configuration
            log("Setting up GitLab Duo licensing and service access tokens", :info)

            # Debug environment variables
            log("DEBUG: Environment variables check:", :info)
            log("  QA_EE_ACTIVATION_CODE: #{ENV['QA_EE_ACTIVATION_CODE'] ? 'SET' : 'NOT SET'}", :info)
            log("  HAS_ADD_ON: #{ENV['HAS_ADD_ON']}", :info)
            log("  ASSIGN_SEATS: #{ENV['ASSIGN_SEATS']}", :info)

            # Copy the Duo setup script to the pod
            log("Copying Duo setup script to pod", :info)
            script_source = File.join(__dir__, '..', 'support', 'gitlab_duo_setup.rb')
            script_destination = '/tmp/scripts/gitlab_duo_setup.rb'
            pod_name = 'webservice'
            
            # Ensure the directory exists in the pod
            kubeclient.execute(pod_name, ["mkdir", "-p", "/tmp/scripts"], container: pod_name)
            
            # Copy the script file
            kubeclient.copy_file_to_pod(script_source, pod_name, script_destination, container: pod_name)
            log("File copied successfully", :info)

            # Create a wrapper script to properly set environment variables
            log("Creating wrapper script with environment variables", :info)
            wrapper_script = <<~BASH
              #!/bin/bash
              export QA_EE_ACTIVATION_CODE='#{ENV['QA_EE_ACTIVATION_CODE']}'
              export HAS_ADD_ON='#{ENV['HAS_ADD_ON'] || 'true'}'
              export ASSIGN_SEATS='#{ENV['ASSIGN_SEATS'] || 'true'}'
              echo "=== Environment Variables Debug ==="
              echo "QA_EE_ACTIVATION_CODE: ${QA_EE_ACTIVATION_CODE:0:10}..."
              echo "HAS_ADD_ON: $HAS_ADD_ON"
              echo "ASSIGN_SEATS: $ASSIGN_SEATS"
              echo "=== Starting Duo Setup ==="
              cd /srv/gitlab && bundle exec rails runner #{script_destination}
            BASH

            # Write the wrapper script to the pod
            wrapper_destination = '/tmp/scripts/duo_setup_wrapper.sh'
            kubeclient.execute(pod_name, ["tee", wrapper_destination], container: pod_name, stdin_data: wrapper_script)
            kubeclient.execute(pod_name, ["chmod", "+x", wrapper_destination], container: pod_name)
            
            # Execute the wrapper script
            log("Executing Duo setup via wrapper script", :info)
            begin
              result = kubeclient.execute(
                pod_name, 
                ["sh", "-c", wrapper_destination], 
                container: pod_name
              )
              log("Duo setup completed successfully", :info)
              log(result, :info) if result && !result.empty?
            rescue Kubectl::Client::Error => e
              log("Duo setup failed: #{e.message}", :error)
              log("Backtrace: #{e.backtrace.join("\n")}", :error) if e.backtrace
              raise e
            end
          end
        end
      end
    end
  end
end
