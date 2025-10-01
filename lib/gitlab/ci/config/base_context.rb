# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      ##
      # Base context class containing shared functionality for YAML and External contexts.
      # Provides common attributes and methods needed for CI configuration processing.
      class BaseContext
        # We try to keep the number of parallel HTTP requests to a minimum to avoid overloading IO.
        MAX_PARALLEL_REMOTE_REQUESTS = 4

        attr_reader :project, :sha, :user, :parent_pipeline, :variables, :logger, :parallel_requests

        def initialize(project: nil, sha: nil, user: nil, parent_pipeline: nil, variables: nil, logger: nil)
          @project = project
          @sha = sha
          @user = user
          @parent_pipeline = parent_pipeline
          @variables = variables || []
          @logger = logger || Gitlab::Ci::Pipeline::Logger.new(project: project)
          @parallel_requests = []
        end

        def mask_variables_from(string)
          variables.reduce(string.dup) do |str, variable|
            if variable[:masked]
              Gitlab::Ci::MaskSecret.mask!(str, variable[:value])
            else
              str
            end
          end
        end

        def execute_remote_parallel_request(lazy_response)
          parallel_requests.delete_if(&:complete?)

          # We are "assuming" that the first request in the queue is the first one to complete.
          # This is good enough approximation.
          parallel_requests.first&.wait unless parallel_requests.size < MAX_PARALLEL_REMOTE_REQUESTS

          parallel_requests << lazy_response.execute
        end
      end
    end
  end
end
