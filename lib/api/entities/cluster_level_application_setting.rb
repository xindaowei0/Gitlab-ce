# frozen_string_literal: true

module API
  module Entities
    class ClusterLevelApplicationSetting < Grape::Entity
      expose :attributes do
        ::ApplicationSetting::CLUSTERWIDE_ATTRIBUTES_KEYS.each do |exposed_attribute|
          expose exposed_attribute,
            if: ->(_, options) {
              options.fetch(:attributes, []).include?(exposed_attribute.to_s)
            } do |record, _|
            encrypted_attributes_keys = ::ApplicationSetting.attr_encrypted_attributes.keys

            if encrypted_attributes_keys.include?(exposed_attribute)
              # TODO: Expose data encrypted with a transit key
              Base64.urlsafe_encode64(
                # rubocop:disable GitlabSecurity/PublicSend -- We call the accessor of the underlying encrypted column so that we send the encrypted value
                record.public_send(::ApplicationSetting.attr_encrypted_attributes.dig(exposed_attribute, :attribute))
                # rubocop:enable GitlabSecurity/PublicSend
              )
            else
              record.attributes[exposed_attribute]
            end
          end
        end
      end

      expose :checksum do |record, options|
        hash = options.fetch(:attributes, []).index_with do |attr|
          record.public_send(attr) # rubocop:disable GitlabSecurity/PublicSend -- We call the accessors so that we checksum with the decrypted value of encrypted fields
        end
        Zlib.crc32(hash.to_json)
      end
    end
  end
end
