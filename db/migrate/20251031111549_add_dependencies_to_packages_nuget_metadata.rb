# frozen_string_literal: true

class AddDependenciesToPackagesNugetMetadata < Gitlab::Database::Migration[2.3]
  milestone '18.6'

  def change
    add_column :packages_nuget_metadata, :dependencies, :jsonb
  end
end
