# frozen_string_literal: true

module API
  module Helpers
    module RemoteDevelopment
      module AgentHelpers
        include Gitlab::Utils::StrongMemoize

        def agent_token
          workspace_token_from_authorization_token
        end
        strong_memoize_attr :agent_token

        def agent
          agent_token.workspace
        end
        strong_memoize_attr :agent

        def check_agent_token
          unauthorized! unless agent_token

          # ::Clusters::AgentTokens::TrackUsageService.new(agent_token).execute
          ServiceResponse.success
        end
      end
    end
  end
end
