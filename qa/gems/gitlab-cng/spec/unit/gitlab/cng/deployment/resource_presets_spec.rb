# frozen_string_literal: true

RSpec.describe Gitlab::Cng::Deployment::ResourcePresets do
  it "returns min resources values preset" do
    expect(described_class.resource_values(described_class::MIN)).to eq({
      gitlab: {
        gitlab_shell: {
          minReplicas: 1,
          resources: { limits: { cpu: "80m", memory: "5M" }, requests: { cpu: "80m", memory: "5M" } }
        },
        kas: {
          minReplicas: 1,
          resources: { limits: { cpu: "10m", memory: "55M" }, requests: { cpu: "10m", memory: "55M" } }
        },
        sidekiq: {
          concurrency: 20,
          minReplicas: 1,
          resources: { limits: { cpu: "900m", memory: "2G" }, requests: { cpu: "900m", memory: "2G" } }
        },
        webservice: {
          workerProcesses: 2,
          minReplicas: 1,
          resources: { limits: { cpu: "300m", memory: "2.5G" }, requests: { cpu: "300m", memory: "2.5G" } }
        }
      },
      redis: {
        master: {
          resources: { limits: { cpu: "100m", memory: "130M" }, requests: { cpu: "100m", memory: "130M" } }
        }
      },
      postgresql: {
        primary: {
          resources: { limits: { cpu: "250m", memory: "260M" }, requests: { cpu: "250m", memory: "260M" } }
        }
      }
    })
  end

  it "returns high resources values preset" do
    expect(described_class.resource_values(described_class::HIGH)).to eq({
      gitlab: {
        gitlab_shell: {
          minReplicas: 1,
          resources: { limits: { cpu: "110m", memory: "7M" }, requests: { cpu: "110m", memory: "7M" } }
        },
        kas: {
          minReplicas: 1,
          resources: { limits: { cpu: "40m", memory: "315M" }, requests: { cpu: "40m", memory: "315M" } }
        },
        sidekiq: {
          concurrency: 40,
          minReplicas: 1,
          resources: { limits: { cpu: 2, memory: "5G" }, requests: { cpu: 2, memory: "5G" } }
        },
        webservice: {
          workerProcesses: 4,
          minReplicas: 1,
          resources: { limits: { cpu: 1, memory: "4G" }, requests: { cpu: 1, memory: "4G" } }
        }
      },
      redis: {
        master: {
          resources: { limits: { cpu: "250m", memory: "260M" }, requests: { cpu: "250m", memory: "260M" } }
        }
      },
      postgresql: {
        primary: {
          resources: { limits: { cpu: "500m", memory: "520M" }, requests: { cpu: "500m", memory: "520M" } }
        }
      }
    })
  end
end
