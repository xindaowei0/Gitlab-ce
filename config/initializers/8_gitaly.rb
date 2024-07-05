# frozen_string_literal: true

require 'uri'

Gitlab.config.repositories.storages.each_key do |storage|
  # Force validation of each address
  Gitlab::GitalyClient.address(storage)
end
