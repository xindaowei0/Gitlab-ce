# frozen_string_literal: true

require 'openssl'

module Gitlab
  module Tracking
    module Helpers
      class Pseudonymiser
        def self.pseudonymise(value)
          salt = Gitlab::CurrentSettings.uuid

          OpenSSL::HMAC.hexdigest('SHA256', salt, value)
        end
      end
    end
  end
end
