# frozen_string_literal: true

require_relative 'kind'

module Gitlab
  module Orchestrator
    module Deployment
      module Configurations
        class AiGateway < Kind
          AI_GATEWAY_CHART_PREFIX = "ai-gateway"
          AI_GATEWAY_CHART_URL = "https://gitlab.com/api/v4/projects/gitlab-org%2fcharts%2fai-gateway-helm-chart/packages/helm/devel"

          # Test signing key to enable direct connection code completions
          # Generated randomly for dev purposes. See more at:
          # https://gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/-/blob/97f54f4b7e43258a39bba7f29f38fe44bd316ce5/example.env#L79
          SIGNING_KEY = <<~KEY
            -----BEGIN PRIVATE KEY-----
            MIIEvwIBADANBgkqhkiG9w0BAQEFAASCBKkwggSlAgEAAoIBAQD35X6SQq7VuIV8
            jRNta9yfQJzVLqfYOFwSqismmvR1/2y/pO7HWsXo1HhkQdzF7U1zJLh8b0PiSkDE
            dpUzkt5b4mPIit7khx7/wMi+t+gi1dpP+gTXxqOB8A/UzvQxBEKhizoGw/hG7vzT
            MYqJRO1xHCYsMNU2TfWuoGR/7RXIidXzXmEShZ6bFeEWqupV7D0X6n8WVMd+NrZZ
            lCNP0O67kCZGpABHcQ/uDUcRhyHYFkGHoSwp7KS2416PXMiRs01VRUG7fnOkgo4C
            zyPWfuzSMjkKPm9gr9P0qYGsNrOBmV0guyLg4JWcVhDvkuh32r/kHrwxwUDYSLyI
            GfAKKmZDAgMBAAECggEAKLfCEdVw0PCywayNKQdIgRf51W0JFhOGfBewvXHs/ty/
            nhLsmEN+sn8DxLlUwWX4YhYBVN8UcBJGOn7yhDrML0eA9asUcBu0VHSer0TslPGP
            dFzazXPL3kdHh8BJN9aSozoyg8ijT/NoBRXkGCasNvdVWyOCQfM4NutoK+MOFZbL
            krtGPWfjTPByaZnV1PDJq95wz6LQeSdNwZLABE4YIrBxg0V1zu1gb0paltHZjPaM
            68rm6Hp78CqI/5v9/RqQaso8aYVdjBaEkEI40CgKZY8Jm04NE4EcQM4Z4IYFc8I/
            Ewj0giQIkZrGuucOA9S8TNqDjerv+8NoLMRCRcTk8QKBgQD9nHZGdW+2+IjShTal
            EzjHH37APQKXYi0R9IESdzRnkUrL/8Rnxe5f7VxmDXJys0+IGo+8JoqGRUWJD8WZ
            oBNW8oqJ4OH/dH07v2W0a0L0Z0Fcq6lv6tFcq1inSLPlk6EW3h4vTlrknuQ6QaKq
            74SksBB4dCGDLlOaL8jldg9YVwKBgQD6O0CciiL3xVdnx4cGHDEjs9UU10z0EeVs
            0gNxdAdkQEdgj9wI1yzNywFXtI+UA26j7207vYcU0hQ029roJN5ogTOkcCuf9WPQ
            RV/+BQhiEJGYmZF8KlWiCB1HTxvc3p04EmIsp1N6yuqoE0jUFIS3A4GYYHPDZwDa
            G8Y+W68d9QKBgQC7aFxqcqusDPqmfrRDxfGGC7sRecQpc+4UP5cFuzrpcY9RMl7D
            xJsDHhbSfwtcwS57SA2BHwXsdNIOl64QeR7xeGdxvdGjgURt22DfsweWLZs6TMv3
            nRE7Jo9rhqkRdEds65RopsE6AkRq3EfFgxuEy2pQaJi/JIO5A6i0D8sFHwKBgQCI
            rtDuMO5E1QCXaX+xsLiOve5IggpAz324YUcMM8rN0earMimIkrCggKDtHW3H9c/7
            sA7EsRQWJWJwNR9v6qOqBdkFm1fY+htZamuyv2EC3/YHmurDHgTEixYjG20mylqq
            hDAoIAYTbr+aq13+qm6L4VhquVTCiYMHoGA7M62F+QKBgQCfTv5XVu+bEEBKyTkf
            oVWjaLbO99zrgRYmZ9zhiRtlYFKefQ4kKxr+SRcia2dxQiNVPh5qUkX6ukvgCEVl
            GoFTlopsX/CbilNarkwa/nvgQQeZAlrFpONifrtfZffV2Cs6wcwYAL8W5qFtl6iy
            ZpLGJZdEWAPTxB6ppnDC75/KOg==
            -----END PRIVATE KEY-----
          KEY

          VALIDATION_KEY = <<~KEY
            -----BEGIN PRIVATE KEY-----
            MIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQDOAJNEB8EoyCAk
            acSevXg5md0/JJGxBrHpIHqDuSf5FEENU0eGCc3PLZh5IjFcijGThMy0r/OMQn/n
            /KAVCLlyPBaLEGsxqXJcW2CmNM24A3zyR4b7ghB+POKJY9lD2JoUWe57+B0IgZuz
            PQbwRvuO7ULsw4xgGoLcoiscYMzKEWuFKDrteim+2vjCif5DDohKZQc3Ic8dwOtL
            2C6+dV2TdyK0JPD7Kc1ONnH3S/VWJ8W5DDO1q5MrwJ+CQMaofHRqpbZrc66i5v2y
            6/ooB0W14D1Qy4GmMIkLnkdP9UcYRHL7cVDv0D+bHs0xIyTXgbZaL78VFUyqeq23
            qR4opOmFAgMBAAECggEABiJ5lZFkN4ew1VoaUzPclwfgUSy7SKSkuwbkPx9OHm/I
            +XxHvqkfaj0MXlxzUIiDrhtKpqgwE4w4wjrWtZRQmXif9JI6RFIB0thHH4v7rbAv
            kgjT7zzSAEBl6qYrkTFWcqa0Sxgkx90RkEaP+gB90KV7fxDaZv5DHrjsRGhpkNbi
            8qtJOrvY6we6nx/YaD3iK69qQk6ktRg1AYUDH3xjBIIzo6brqlL2NJ+Q4VerrHFU
            2EhTXto+4Y51Qjpas5B7DHmEhghZtYsMceuqFNvDQgGg1IsBPB4icTIREzHJ0rj3
            Xgh5DMJGYb0p7Ktm74jciTdFIHeDMUCLoxxSPTZavQKBgQDs1njL0VR1hZKiGihO
            fP0L3BwNL0H6uqKOlPP+DwdnNv7Q99xMKe9qcGWeiFXrLDkVMkd0M2LfU4SH5XUO
            mt0YSC7Fn/pwozbk61k9+oEnL9cwDpwFwr46ccY6hmp3iihLTrgDuAi0CMSurZrC
            mnqOOAxuSq6D7a/yhNKdEvckqwKBgQDeq2tIXlWVPXBY6CgIhUakq0oqHn35lhx4
            CJuc1cujm1C68/UiZvxRK1LLAcFlDLl7+lnCSKnNn6fwK+jCsEsGT8ZuCJ2FznGH
            wN6B3qrgEsB+FgC6qLir/o83E8I0tSOITaWHHvIc/l1PuXHJbwfCd2yB1sdeshID
            x9o38/pKjwKBgH1YQRQ11IpiSCnMyDpKAi7Nrnb35OaK8k+d28hBMfzZaWE1XP1e
            UFy34cBWjYpqnEdwlcqVC6YAcKrvsNUq9wrL4R0svwHwD7R2LoQT2VjhA/VmNgMC
            f2U1I+GDlENx9kNtBQzK0Khf36BHNxn5YhV06ndQxS4DlNQ4obMJ/40DAoGBAIWm
            DfaZ6HRzNAOpFJ5IoGYmCZXOR36PAvdo8z3ndRr2FjagRvonJjrx7fe7TgEA6jPn
            yAg85O5ubbZSJJr2hZF8QHW65hFyH+KDeQoqRBXKK4+CVV2z92QEnqFIUsCgGHuv
            XzMC9/8/DXLUs99brSSj2ZT0/SVxbC6ovennnssxAoGALtm2AUBMgsU6b9B+Fp2L
            ZBQSwkyd3bOD7sFJHhbmiRE/ag2lsaE+dNg9H42fhOV0MXfPkEBWCIaGt931T5+q
            FVATlTTDAx2CRmJCOyXkQ6mGBFTkQPqDwmWvwjbK9B5r0SnGfCpk4uEYWoYYsX05
            t14Huwf9VVUTCfEi0+wWcko=
            -----END PRIVATE KEY-----
          KEY

          attr_reader :ai_gateway_port

          # @param [Integer] ai_gateway_port Port number for AI Gateway service
          def initialize(ai_gateway_port: 30081, **kwargs)
            @ai_gateway_port = ai_gateway_port
            super(**kwargs)
          end

          # Override to install AI Gateway after main deployment
          #
          # @return [void]
          def run_post_deployment_setup
            super

            install_ai_gateway
            apply_duo_license

            # Add debugging to understand why script isn't outputting
            debug_script_execution
            execute_duo_setup_with_debugging
          end

          def values
            super.deep_merge({
              gitlab: {
                webservice: {
                  extraEnv: {
                    AI_GATEWAY_URL: "#{gitlab_url}:#{ai_gateway_port}",
                    LLM_DEBUG: "true"
                  }
                }
              }
            })
          end

          private

          def debug_script_execution
            log("=== Starting Duo Setup Debug ===", :info)

            # Use the same pattern as apply_duo_license - direct pod name
            gitlab_pod = "gitlab-webservice"

            log("Using GitLab pod: #{gitlab_pod}", :info)

            # Check if script exists
            script_check = kubeclient.execute(
              gitlab_pod,
              ["ls", "-la", "/tmp/scripts/gitlab_duo_setup.rb"]
            )
            log("Script file check: #{script_check}", :info)

            # Test basic Rails runner
            basic_test = kubeclient.execute(
              gitlab_pod,
              ["/srv/gitlab/bin/rails", "runner", "puts 'Rails runner works'"]
            )
            log("Rails runner test: #{basic_test}", :info)

          rescue StandardError => e
            log("Debug failed: #{e.message}", :error)
          end

          def execute_duo_setup_with_debugging
            gitlab_pod = "gitlab-webservice"

            # Use a simple script file approach instead of complex Rails runner command
            command = ["/srv/gitlab/bin/rails", "runner", "/tmp/scripts/gitlab_duo_setup.rb"]

            result = kubeclient.execute(gitlab_pod, command)
            log("Duo setup execution result: #{result}", :info)

          rescue StandardError => e
            log("Duo setup failed: #{e.message}", :error)
            log("Backtrace: #{e.backtrace.first(3).join('\n')}", :error)
          end

          def apply_duo_license
            script_path = File.expand_path('../../support/gitlab_duo_setup.rb', __dir__)

            # Pass environment variables directly to the pod execution
            env_vars = {
              'QA_EE_ACTIVATION_CODE' => ENV['QA_EE_ACTIVATION_CODE'],
              'HAS_ADD_ON' => ENV['HAS_ADD_ON'] || 'true',
              'ASSIGN_SEATS' => ENV['ASSIGN_SEATS'] || 'true'
            }

            # Debug: Check environment variables before proceeding
            log("DEBUG: Environment variables check:", :info)
            log("  QA_EE_ACTIVATION_CODE: #{ENV['QA_EE_ACTIVATION_CODE'] ? 'SET' : 'NOT SET'}", :info)
            log("  HAS_ADD_ON: #{ENV['HAS_ADD_ON']}", :info)
            log("  ASSIGN_SEATS: #{ENV['ASSIGN_SEATS']}", :info)

            log("Copying Duo setup script to pod", :info)
            kubeclient.execute(
              "gitlab-webservice",
              ["mkdir", "-p", "/tmp/scripts"]
            )

            kubeclient.execute(
              "gitlab-webservice",
              ["chmod", "777", "/tmp/scripts"]
            )

            kubeclient.copy_file_to_pod(
              script_path,
              "gitlab-webservice",
              "/tmp/scripts/gitlab_duo_setup.rb"
            )

            kubeclient.execute(
              "gitlab-webservice",
              ["chmod", "755", "/tmp/scripts/gitlab_duo_setup.rb"]
            )

            log("Executing Duo setup script with environment variables", :info)
            kubeclient.execute(
              "gitlab-webservice",
              ["/srv/gitlab/bin/rails", "runner", "/tmp/scripts/gitlab_duo_setup.rb"],
              env: env_vars
            )
          end

          def install_ai_gateway
            log("Installing AI Gateway chart", :info)
            helm_client.add_helm_chart(AI_GATEWAY_CHART_PREFIX, AI_GATEWAY_CHART_URL)
            helm_client.repo_update(AI_GATEWAY_CHART_PREFIX)

            helm_client.upgrade(
              AI_GATEWAY_CHART_PREFIX,
              "#{AI_GATEWAY_CHART_PREFIX}/#{AI_GATEWAY_CHART_PREFIX}",
              namespace: namespace,
              timeout: "1m",
              values: ai_gateway_values.deep_stringify_keys.to_yaml,
              args: ["--wait-for-jobs"]
            )

            patch_ai_gateway_service
          end

          def patch_ai_gateway_service
            log("Patching AI Gateway service to NodePort", :info)
            patch_data = {
              spec: {
                type: 'NodePort',
                ports: [
                  {
                    name: 'http',
                    port: 80,
                    targetPort: 5052,
                    protocol: 'TCP',
                    nodePort: ai_gateway_port
                  }
                ]
              }
            }.to_json

            kubeclient.patch('svc', 'ai-gateway', patch_data)
          end

          def ai_gateway_values
            {
              image: {
                tag: "latest"
              },
              gitlab: {
                url: "https://#{gitlab_domain}",
                apiUrl: "https://#{gitlab_domain}/api/v4/"
              },
              extraEnvironmentVariables: [
                {
                  name: "AIGW_CUSTOM_MODELS__ENABLED",
                  value: "true"
                },
                {
                  name: "AIGW_FASTAPI__OPENAPI_URL",
                  value: "/openapi.json"
                },
                {
                  name: "AIGW_AUTH__BYPASS_EXTERNAL",
                  value: "true"
                },
                {
                  name: "AIGW_FASTAPI__DOCS_URL",
                  value: "/docs"
                },
                {
                  name: "AIGW_FASTAPI__API_PORT",
                  value: "5052"
                },
                {
                  name: "AIGW_MOCK_MODEL_RESPONSES",
                  value: "true"
                },
                {
                  name: "AIGW_LOGGING__LEVEL",
                  value: "debug"
                },
                {
                  name: "AIGW_LOGGING__FORMAT_JSON",
                  value: "true"
                },
                {
                  name: "AIGW_LOGGING__TO_FILE",
                  value: "modelgateway_debug.log"
                },
                {
                  name: "AIGW_SELF_SIGNED_JWT__SIGNING_KEY",
                  value: SIGNING_KEY
                },
                {
                  name: "AIGW_SELF_SIGNED_JWT__VALIDATION_KEY",
                  value: VALIDATION_KEY
                },
                {
                  name: "CLOUD_CONNECTOR_SERVICE_NAME",
                  value: "gitlab-ai-gateway"
                },
                {
                  name: "AIGW_FASTAPI__USE_SSL",
                  value: "true"
                },
                {
                  name: "AIGW_FASTAPI__SSL_CERT_PATH",
                  value: "/etc/ssl/certs/ssl-cert-snakeoil.pem"
                },
                {
                  name: "AIGW_FASTAPI__SSL_KEY_PATH",
                  value: "/etc/ssl/private/ssl-cert-snakeoil.key"
                }
              ]
            }
          end

          def helm_client
            @helm_client ||= Helm::Client.new
          end
        end
      end
    end
  end
end
