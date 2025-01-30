# frozen_string_literal: true

# The explicit schema version check is needed because during our migration rollback testing,
# `EncryptionKey.connected?` could be cached and return true even though the table doesn't exist
return unless EncryptionKey.connected?
return unless EncryptionKey.table_exists?
return unless ActiveRecord::Migrator.current_version >= 20250109162656
return if Gitlab::Database.read_only?

Gitlab::Database::Encryption::KeyInitializer.populate!
