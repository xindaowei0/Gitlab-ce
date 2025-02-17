# frozen_string_literal: true

require "thor"
require "require_all"
require "uri"
require "tty-prompt"

require_rel "lib/helpers/**/*.rb"
require_rel "lib/**/*.rb"
require_rel "commands/**/*.rb"

module Gitlab
  module Omnibus

    class CLI < Commands::Command
      extend Helpers::Thor

      Error = Class.new(StandardError)

      # Exit with non 0 status code if any command fails
      #
      # @return [Boolean]
      def self.exit_on_failure?
        true
      end

      register_commands(Commands::Version)      

      desc "create [SUBCOMMAND]", "Manage container creation"
      subcommand "create", Commands::Create

      desc "destroy [SUBCOMMAND]", "Manage container destruction"
      subcommand "destroy", Commands::Destroy

    end
  end
end
