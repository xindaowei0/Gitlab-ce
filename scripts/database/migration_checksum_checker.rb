# frozen_string_literal: true

# Checks for presence of migration checksum files when adding new migrations
class MigrationChecksumChecker
  MIGRATION_DIRS = %w[db/migrate db/post_migrate].freeze
  CHECKSUM_DIR = 'db/schema_migrations'
  ERROR_CODE = 1

  Result = Struct.new(:error_code, :error_message)

  def initialize
    @missing_checksums = []
  end

  def check
    check_for_missing_checksums

    return if missing_checksums.empty?

    Result.new(ERROR_CODE, "\e[31mError: Missing checksum files for migrations\n\n#{message}\e[0m")
  end

  private

  attr_reader :missing_checksums

  def check_for_missing_checksums
    MIGRATION_DIRS.each do |migration_dir|
      next unless Dir.exist?(migration_dir)

      Dir[File.join(migration_dir, '*.rb')].each do |migration_file|
        timestamp = extract_timestamp(migration_file)
        next unless timestamp

        checksum_file = File.join(CHECKSUM_DIR, timestamp)

        @missing_checksums << "Missing checksum file for migration: #{migration_file}" unless File.exist?(checksum_file)
      end
    end
  end

  def extract_timestamp(filename)
    file_basename = File.basename(filename)
    match = /\A(\d+)_/.match(file_basename)
    match ? match[1] : nil
  end

  def message
    missing_checksums.map { |error| "#{error}\n" }.join('')
  end
end
