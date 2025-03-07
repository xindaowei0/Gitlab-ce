# frozen_string_literal: true

RSpec.describe Gitlab::Orchestrator::Commands::Destroy do
  include_context "with command testing helper"

  describe "cluster command" do
    let(:prompt) { instance_double(TTY::Prompt, yes?: prompt_response) }
    let(:prompt_response) { true }
    let(:command_name) { "cluster" }

    before do
      allow(Gitlab::Orchestrator::Kind::Cluster).to receive(:destroy)
      allow(TTY::Prompt).to receive(:new).and_return(prompt)
    end

    it "defines cluster command" do
      expect_command_to_include_attributes(command_name, {
        description: "Destroy kind cluster created for kind type deployments",
        usage: command_name
      })
    end

    context "with accepted prompt" do
      it "invokes kind cluster deletion" do
        invoke_command(command_name, [])

        expect(Gitlab::Orchestrator::Kind::Cluster).to have_received(:destroy)
      end
    end

    context "with rejected prompt" do
      let(:prompt_response) { false }

      it "skips cluster deletion" do
        invoke_command(command_name, [])

        expect(Gitlab::Orchestrator::Kind::Cluster).not_to have_received(:destroy)
      end
    end
  end

  describe "deployment command" do
    let(:prompt) { instance_double(TTY::Prompt, yes?: prompt_response) }
    let(:prompt_response) { true }
    let(:command_name) { "deployment" }

    before do
      allow(Gitlab::Orchestrator::Deployment::Installation).to receive(:uninstall)
      allow(TTY::Prompt).to receive(:new).and_return(prompt)
    end

    it "defines deployment command" do
      expect_command_to_include_attributes(command_name, {
        description: "Destroy specific deployment and all it's resources, " \
          "where NAME is helm relase name. " \
          "Default: gitlab",
        name: command_name,
        usage: "#{command_name} [NAME]"
      })
    end

    context "with accepted prompt" do
      let(:kind_cleanup) { instance_double(Gitlab::Orchestrator::Deployment::Configurations::Cleanup::Kind) }
      let(:configuration) { "kind" }

      before do
        allow(Gitlab::Orchestrator::Deployment::Configurations::Cleanup::Kind).to receive(:new).and_return(kind_cleanup)
      end

      context "without type argument" do
        before do
          allow(prompt).to receive(:select).and_return(configuration)
        end

        it "fetches deployment type via prompt" do
          invoke_command(command_name, ["gitlab"], {})

          expect(Gitlab::Orchestrator::Deployment::Configurations::Cleanup::Kind).to have_received(:new).with("gitlab")
          expect(prompt).to have_received(:select).with(
            "Select deployment configuration type:",
            array_including(configuration)
          )
          expect(Gitlab::Orchestrator::Deployment::Installation).to have_received(:uninstall).with(
            "gitlab",
            cleanup_configuration: kind_cleanup,
            timeout: "10m"
          )
        end
      end

      context "with type argument" do
        it "fetches deployment type via argument" do
          invoke_command(command_name, ["test-deploy"], { type: configuration, timeout: "5m", namespace: "test" })

          expect(Gitlab::Orchestrator::Deployment::Configurations::Cleanup::Kind).to have_received(:new).with("test")
          expect(Gitlab::Orchestrator::Deployment::Installation).to have_received(:uninstall).with(
            "test-deploy",
            cleanup_configuration: kind_cleanup,
            timeout: "5m"
          )
        end
      end
    end

    context "with rejected prompt" do
      let(:prompt_response) { false }

      it "skips deployment deletion" do
        invoke_command(command_name, [], { name: "gitlab" })

        expect(Gitlab::Orchestrator::Deployment::Installation).not_to have_received(:uninstall)
      end
    end
  end

  describe "instance command" do
    let(:prompt) { instance_double(TTY::Prompt, yes?: prompt_response) }
    let(:prompt_response) { true }
    let(:command_name) { "instance" }
    let(:instance_type) { "docker" }
    let(:instance_name) { "gitlab" }

    before do
      allow(Gitlab::Orchestrator::Instance::Installation).to receive(:destroy_docker)
      allow(TTY::Prompt).to receive(:new).and_return(prompt)
    end

    it "defines instance command" do
      expect_command_to_include_attributes(command_name, {
        description: "Destroy specific instance and all its resources, " \
          "where TYPE is instance type (e.g. docker) and NAME is instance name. " \
          "Default: #{Gitlab::Orchestrator::Commands::Subcommands::Instance::DEFAULT_CONTAINER_NAME}",
        usage: "#{command_name} [TYPE] [NAME]"
      })
    end

    context "with docker type" do
      context "with accepted prompt" do
        it "invokes docker instance deletion" do
          invoke_command(command_name, [instance_type, instance_name])

          expected_message = "Are you sure you want to delete #{instance_type} instance '#{instance_name}'?"
          expect(prompt).to have_received(:yes?).with(expected_message)
          expect(Gitlab::Orchestrator::Instance::Installation).to have_received(:destroy_docker).with(instance_name)
        end

        context "with force option" do
          it "skips the prompt and invokes docker instance deletion" do
            invoke_command(command_name, [instance_type, instance_name], { force: true })

            expect(prompt).not_to have_received(:yes?)
            expect(Gitlab::Orchestrator::Instance::Installation).to have_received(:destroy_docker).with(instance_name)
          end
        end
      end

      context "with rejected prompt" do
        let(:prompt_response) { false }

        it "skips instance deletion" do
          invoke_command(command_name, [instance_type, instance_name])

          expect(Gitlab::Orchestrator::Instance::Installation).not_to have_received(:destroy_docker)
        end
      end
    end

    context "with unsupported type" do
      let(:instance_type) { "unsupported" }

      it "raises an error" do
        expect { invoke_command(command_name, [instance_type, instance_name]) }
          .to raise_error(Thor::Error, "Unsupported instance type: #{instance_type}")
      end
    end
  end
end
