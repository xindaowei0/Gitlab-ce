# frozen_string_literal: true

module Gitlab
  module Omnibus
    module Commands
      # Basic command to print the version of omnibus orchestrator
      #
      class Version < Command
        desc "version", "Print omnibus orchestrator version"
        def version
          puts Omnibus::VERSION
        end
      end
    end
  end
end