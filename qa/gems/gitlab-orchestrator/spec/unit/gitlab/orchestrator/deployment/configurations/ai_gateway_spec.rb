# frozen_string_literal: true

RSpec.describe Gitlab::Orchestrator::Deployment::Configurations::AiGateway do
  subject(:configuration) do
    described_class.new(
      namespace: "gitlab",
      ci: false,
      gitlab_domain: "domain",
      admin_password: "password",
      admin_token: "token",
      host_http_port: 80,
      host_ssh_port: 22,
      host_registry_port: 5000,
      ai_gateway_port: 30081,
      resource_preset: "default"
    )
  end

  let(:kubeclient) { instance_double(Gitlab::Orchestrator::Kubectl::Client) }

  before do
    allow(kubeclient).to receive_messages(execute: true, copy_file_to_pod: true, patch: true)
    allow(configuration).to receive_messages(kubeclient: kubeclient, install_ai_gateway: true, apply_duo_license: true)
    allow_any_instance_of(Gitlab::Orchestrator::Helpers::Output).to receive(:mask_secrets).and_return("masked_string")

    # Mock the method that requires the file
    allow(Gitlab::Orchestrator::Kind::Cluster).to receive(:host_port_mapping).and_return(30081)
  end

  it "returns correct default ai_gateway_port" do
    expect(configuration.ai_gateway_port).to eq(30081)
  end

  it "returns correct default gitlab_url" do
    expect(configuration.gitlab_url).to eq("http://gitlab.domain")
  end

  it 'merges values with AI Gateway specific settings' do
    configuration = described_class.new(
      resource_preset: 'default',
      namespace: 'gitlab',
      ci: false,
      gitlab_domain: 'domain'
    )

    expect(configuration.values[:gitlab][:webservice][:extraEnv]).to eq({
      AI_GATEWAY_URL: "http://gitlab.domain:30081",
      LLM_DEBUG: "true"
    })
  end

  it "runs post deployment setup" do
    expect { configuration.run_post_deployment_setup }.not_to raise_error
  end

  context "when running post deployment setup" do
    it "installs AI Gateway" do
      expect(configuration).to receive(:install_ai_gateway)
      configuration.run_post_deployment_setup
    end

    it "applies Duo license" do
      expect(configuration).to receive(:apply_duo_license)
      configuration.run_post_deployment_setup
    end
  end
end
