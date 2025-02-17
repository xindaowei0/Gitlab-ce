# frozen_string_literal: true

module Gitlab
  module Omnibus
    module Commands
      class Version < Command
        desc "version", "Print omnibus orchestrator version"
        def version
          puts Omnibus::VERSION
        end
      end
    end
  end
end