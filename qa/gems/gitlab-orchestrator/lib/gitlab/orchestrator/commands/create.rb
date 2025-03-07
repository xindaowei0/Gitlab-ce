# frozen_string_literal: true

require_relative "subcommands/deployment"
require_relative "subcommands/instance"

module Gitlab
  module Orchestrator
    module Commands
      # Create command composed of subcommands that create various resources needed for CNG deployment
      #
      class Create < Command
        # TODO: without separate cluster creation command, create subcommands are somewhat redundant,
        # consider removing
        desc "deployment [TYPE]", "Create specific type of deployment"
        subcommand "deployment", Subcommands::Deployment

        desc "instance [TYPE]", "Create specific type of instance"
        subcommand "instance", Subcommands::Instance
      end
    end
  end
end
