# frozen_string_literal: true

RSpec.describe Gitlab::Omnibus::Commands::Subcommands::Deployment do
  include_context "with command testing helper"

  describe "docker deployment command" do
    let(:command_name) { "docker" }

    it "defines docker deployment" do
      expect_command_to_include_attributes(command_name, {
        description: "Create Omnibus deployment on a docker container where NAME is GitLab Omnibus release. " \
          "Default: gitlab/gitlab-ee:latest",
        name: command_name,
        usage: "#{command_name} [NAME]"
      })
    end
  end
end
