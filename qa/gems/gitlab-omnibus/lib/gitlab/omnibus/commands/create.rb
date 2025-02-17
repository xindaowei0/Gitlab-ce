# frozen_string_literal: true

require_relative "subcommands/deployment"

module Gitlab
  module Omnibus
    module Commands
      class Create < Command
        desc "deployment [TYPE]", "Create specific type of deployment"
        subcommand "deployment", Subcommands::Deployment
      end
    end
  end
end