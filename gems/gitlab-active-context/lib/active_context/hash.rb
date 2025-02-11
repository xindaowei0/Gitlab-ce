# frozen_string_literal: true

module ActiveContext
  class Hash
    def self.consitent_hash(number, data)
      Digest::SHA256.hexdigest(data).hex % number # rubocop: disable Fips/OpenSSL -- used for data distribution, not for security
    end
  end
end
