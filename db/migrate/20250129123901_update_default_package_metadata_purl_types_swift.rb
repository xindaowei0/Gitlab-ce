# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class UpdateDefaultPackageMetadataPurlTypesSwift < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  disable_ddl_transaction!

  PARTIALLY_ENABLED_SYNC = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14].freeze
  FULLY_ENABLED_SYNC     = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15].freeze

  def change
    change_column_default :application_settings, :package_metadata_purl_types,
      from: PARTIALLY_ENABLED_SYNC, to: FULLY_ENABLED_SYNC
  end
end
