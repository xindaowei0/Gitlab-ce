# frozen_string_literal: true

module Gitlab
  module Omnibus
    module Commands
      class Destroy < Command
        desc "docker [NAME]", "Destroy a Docker container matching [NAME]"
        def docker(name)
          docker_client = Docker::Client.new
          docker_client.destroy_container(name)
        end
      end
    end
  end
end