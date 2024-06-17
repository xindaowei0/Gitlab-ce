# frozen_string_literal: true

module SensitiveAttributes
  extend ActiveSupport::Concern

  class_methods do
    def sensitive_attributes
      attributes = []

      if respond_to?(:attr_encrypted_encrypted_attributes)
        # Per https://github.com/attr-encrypted/attr_encrypted/blob/a96693e9a2a25f4f910bf915e29b0f364f277032/lib/attr_encrypted.rb#L413
        attributes.concat attr_encrypted_encrypted_attributes.keys
        attributes.concat attr_encrypted_encrypted_attributes.values.map { |v| v[:attribute] }
        attributes.concat attr_encrypted_encrypted_attributes.values.map { |v| "#{v[:attribute]}_iv" }
      end

      if respond_to?(:token_authenticatable_all_fields)
        attributes += token_authenticatable_fields
      end

      attributes
    end
  end
end
