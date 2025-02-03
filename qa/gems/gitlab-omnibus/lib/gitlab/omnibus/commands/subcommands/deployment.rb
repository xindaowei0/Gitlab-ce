# frozen_string_literal: true

require "socket"

module Gitlab
  module Omnibus
    module Commands
      module Subcommands
        class Deployment < Command
          DEFAULT_OMNIBUS_RELEASE_NAME = "EE"

          class << self

            def method_added(name)
              # TODO: Add common options here

              super
            end
          end

          desc "docker [NAME]", "Create Omnibus deployment on a docker container where NAME is GitLab Omnibus release. " \
            "Default: #{DEFAULT_OMNIBUS_RELEASE_NAME}"
          option :configuration,
            desc: "Omnibus instance configuration",
            type: :string,
            default: "default"
          def docker(name = DEFAULT_OMNIBUS_RELEASE_NAME)
            puts "Creating Omnibus deployment for #{name} release with #{options[:configuration]} Omnibus configuration"
          end
        end
      end
    end
  end
end
