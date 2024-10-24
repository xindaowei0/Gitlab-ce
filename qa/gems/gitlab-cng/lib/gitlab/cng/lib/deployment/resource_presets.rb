# frozen_string_literal: true

module Gitlab
  module Cng
    module Deployment
      # Kubernetes resource limit presets based on desired load: https://docs.gitlab.com/charts/architecture/resource-usage.html
      #
      class ResourcePresets
        MIN = "min"
        HIGH = "high"

        class << self
          # Kubernetes resources values for given preset
          #
          # @param [String] preset_name
          # @return [Hash]
          def resource_values(preset_name)
            presets.fetch(preset_name)
          end

          private

          # Different resources presets and replicas count
          #
          # @return [Hash]
          def presets
            # force single replica for components to simplify log analysis
            @presets ||= {
              MIN => {
                gitlab: {
                  gitlab_shell: {
                    minReplicas: 1,
                    resources: resources("80m", "5M")
                  },
                  webservice: {
                    workerProcesses: 2,
                    minReplicas: 1,
                    resources: resources("300m", "2.5G")
                  },
                  sidekiq: {
                    concurrency: 20,
                    minReplicas: 1,
                    resources: resources("900m", "2G")
                  },
                  kas: {
                    minReplicas: 1,
                    resources: resources("10m", "55M")
                  }
                },
                redis: {
                  master: {
                    resources: resources("100m", "130M")
                  }
                },
                postgresql: {
                  primary: {
                    resources: resources("250m", "260M")
                  }
                }
              },
              HIGH => {
                gitlab: {
                  gitlab_shell: {
                    minReplicas: 1,
                    resources: resources("110m", "7M")
                  },
                  webservice: {
                    workerProcesses: 4,
                    minReplicas: 1,
                    resources: resources(1, "4G")
                  },
                  sidekiq: {
                    concurrency: 40,
                    minReplicas: 1,
                    resources: resources(2, "5G")
                  },
                  kas: {
                    minReplicas: 1,
                    resources: resources("40m", "315M")
                  }
                },
                redis: {
                  master: {
                    resources: resources("250m", "260M")
                  }
                },
                postgresql: {
                  primary: {
                    resources: resources("500m", "520M")
                  }
                }
              }
            }
          end

          # Kubernetes resources configuration
          #
          # @param [<String, Integer>] cpu_r
          # @param [String] memory_r
          # @param [<String, Integer>] cpu_l
          # @param [String] memory_l
          # @return [Hash]
          def resources(cpu_r, memory_r, cpu_l = nil, memory_l = nil)
            cpu_l ||= cpu_r
            memory_l ||= memory_r

            {
              requests: {
                cpu: cpu_r,
                memory: memory_r
              },
              limits: {
                cpu: cpu_l,
                memory: memory_l
              }
            }
          end
        end
      end
    end
  end
end
