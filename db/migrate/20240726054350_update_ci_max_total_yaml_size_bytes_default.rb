# frozen_string_literal: true

class UpdateCiMaxTotalYamlSizeBytesDefault < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.3'

  NEW_DEFAULT = 2.megabytes * 150
  OLD_DEFAULT = 1.megabyte * 150

  def up
    change_column_default :application_settings, :ci_max_total_yaml_size_bytes, NEW_DEFAULT
  end

  def down
    change_column_default :application_settings, :ci_max_total_yaml_size_bytes, OLD_DEFAULT
  end
end
