# frozen_string_literal: true

module API
  module Entities
    module Clusters
      class ReceptiveAgent < Grape::Entity
        expose :agent_id, as: :id
        expose :token
        expose :url
        expose :ca_cert
        expose :client_key
        expose :client_cert
        expose :tls_host

        def token
          return unless object.private_key

          Base64.encode64(object.private_key)
        end
      end
    end
  end
end
