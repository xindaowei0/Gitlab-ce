# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillPackagesComposerPackagesTable, feature_category: :package_registry do
  let!(:organization) { table(:organizations).create!(name: 'organization', path: 'organization') }

  let!(:namespace) do
    table(:namespaces).create!(name: 'group-1', path: 'group-1', type: 'Group', organization_id: organization.id)
  end

  let!(:project) do
    table(:projects).create!(name: 'project 2', path: 'project-1', project_namespace_id: namespace.id,
      namespace_id: namespace.id, organization_id: organization.id)
  end

  let!(:package_1) do
    table(:packages_packages).create!(name: 'test 1', version: '1.0.0', package_type: 6, project_id: project.id)
  end

  let!(:package_2) do
    table(:packages_packages).create!(name: 'test 2', version: '1.0.0', package_type: 6, project_id: project.id)
  end

  let!(:package_1_metadatum) do
    table(:packages_composer_metadata).create!(package_id: package_1.id, project_id: project.id,
      target_sha: SecureRandom.hex(32))
  end

  let!(:starting_id) { table(:packages_packages).minimum(:id) }
  let!(:end_id) { table(:packages_packages).maximum(:id) }

  let!(:migration) do
    described_class.new(
      start_id: starting_id,
      end_id: end_id,
      batch_table: :packages_packages,
      batch_column: :id,
      sub_batch_size: 2,
      pause_ms: 0,
      connection: ::ApplicationRecord.connection
    )
  end

  it 'creates entries in packages_composer_packages table', :aggregate_failures do
    # Delete all rows from packages_composer_packages inserted with the database triggers
    ApplicationRecord.connection.execute(<<~SQL)
      DELETE FROM packages_composer_packages
    SQL

    migration.perform

    count = ApplicationRecord.connection.select_value(<<~SQL)
      SELECT COUNT(*) FROM packages_composer_packages
    SQL

    expect(count).to eq(2)

    composer_package_1 = find_composer_package(package_1.id)
    composer_package_2 = find_composer_package(package_2.id)

    expect(composer_package_1).to eq(
      package_1.attributes.except('package_type').merge(
        Packages::Composer::Metadatum.find(package_1_metadatum.id).attributes_before_type_cast.except('package_id')
      )
    )

    expect(composer_package_2).to include(package_2.attributes.except('package_type'))
  end

  def find_composer_package(id)
    ApplicationRecord.connection.select_one(<<~SQL)
      SELECT * FROM packages_composer_packages WHERE id = #{id}
    SQL
  end
end
