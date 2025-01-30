# frozen_string_literal: true

module SystemAccess
  class EncryptedDataRotationWorker
    include ApplicationWorker

    urgency :low
    worker_resource_boundary :cpu
    idempotent!
    deduplicate :until_executed
    data_consistency :delayed

    feature_category :system_access

    def perform(class_name, id)
      klass = class_name.constantize
      record = klass.find_by_id(id)

      return unless record

      klass.attr_encrypted_attributes.each_key do |attr|
        record.public_send(:"#{attr}=", record.public_send(attr)) # rubocop:disable GitlabSecurity/PublicSend: -- We need it.
        record.save!
      rescue OpenSSL::Cipher::CipherError => ex
        ex.full_message.lines.each { |l| puts l }
      end
    end
  end
end
