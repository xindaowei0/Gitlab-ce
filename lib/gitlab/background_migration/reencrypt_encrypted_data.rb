# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class ReencryptEncryptedData < BatchedMigrationJob
      # operation_name :my_operation # This is used as the key on collecting metrics
      # scope_to ->(relation) { relation.where(column: "value") }
      feature_category :system_access

      job_arguments :model_class_name

      def perform
        model = model_class_name.constantize
        encrypted_fields = model.attr_encrypted_attributes
        key_fingerprint = Gitlab::Database::Encryption::KeyProviderService.new(key_type(model)).encryption_key.id
        encryption_key_id = EncryptionKey.find_by_fingerprint(key_fingerprint).id
        logger.info(message: "Re-encrypting #{model} with #{key_fingerprint}", model: model, key_fingerprint: key_fingerprint)

        each_sub_batch do |sub_batch|
          query = model.column_names.include?(:encryption_key_id) ? sub_batch.where.not(encryption_key_id: encryption_key_id) : sub_batch
          query.each do |record|
            reencrypts_legacy_encryption(record, encrypted_fields)
          end
        end
      end

      private

      def logger
        @logger ||= Gitlab::BackgroundMigration::Logger.build
      end

      def key_type(model)
        key_definitions = model.attr_encrypted_attributes.each_with_object(Set.new) do |(_attr, opts), memo|
          memo.add(opts[:key])
        end
        raise MultipleDifferentKeysForAttrEncrypted unless key_definitions.one?

        key_definitions.last
      end

      def reencrypts_legacy_encryption(record, attributes)
        attributes.each do |attr|
          record.public_send(:"#{attr}=", record.public_send(attr))
        end
        record.save!
      end
    end
  end
end
