# frozen_string_literal: true

# RsaKeyValidator
#
# Custom validator for RSA private keys.
#
#   class Project < ActiveRecord::Base
#     validates :signing_key, rsa_key: true
#   end
#
class RsaKeyValidator < ActiveModel::EachValidator
  class << self
    def valid_rsa_key?(value)
      return false unless value

      OpenSSL::PKey::RSA.new(value)
    rescue OpenSSL::PKey::RSAError
      false
    end
  end

  def validate_each(record, attribute, value)
    unless self.class.valid_rsa_key?(value)
      record.errors.add(attribute, "is not a valid RSA key")
    end
  end
end
