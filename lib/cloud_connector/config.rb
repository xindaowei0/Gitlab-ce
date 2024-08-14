# frozen_string_literal: true

module CloudConnector
  module Config
    extend self
    include Gitlab::Utils::StrongMemoize

    def base_url
      Gitlab.config.cloud_connector.base_url
    end

    def base_uri
      URI.parse(base_url)
    end
    strong_memoize_attr :base_uri
  end
end
