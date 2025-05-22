# frozen_string_literal: true

class ChangeGeoConcurrencyDefaultSettings < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  def up
    # Some customers somehow took an upgrade path that led to their `geo_nodes` table not having
    # some columns, which caused this migration to error. So we need to check for missing columns
    # and add them. See https://gitlab.com/gitlab-org/gitlab/-/issues/543146
    if column_exists?(:geo_nodes, :repos_max_capacity)
      change_column_default(:geo_nodes, :repos_max_capacity, from: 25, to: 10)
    else
      add_column :geo_nodes, :repos_max_capacity, :integer, default: 10
    end

    if column_exists?(:geo_nodes, :verification_max_capacity)
      change_column_default(:geo_nodes, :verification_max_capacity, from: 100, to: 10)
    else
      add_column :geo_nodes, :verification_max_capacity, :integer, default: 10
    end

    if column_exists?(:geo_nodes, :minimum_reverification_interval)
      change_column_default(:geo_nodes, :minimum_reverification_interval, from: 7, to: 90)
    else
      add_column :geo_nodes, :minimum_reverification_interval, :integer, default: 90
    end

    if column_exists?(:geo_nodes, :container_repositories_max_capacity)
      change_column_default(:geo_nodes, :container_repositories_max_capacity, from: 10, to: 2)
    else
      add_column :geo_nodes, :container_repositories_max_capacity, :integer, default: 2
    end
  end

  def down
    if column_exists?(:geo_nodes, :repos_max_capacity)
      change_column_default(:geo_nodes, :repos_max_capacity, from: 10, to: 25)
    end

    if column_exists?(:geo_nodes, :verification_max_capacity)
      change_column_default(:geo_nodes, :verification_max_capacity, from: 10, to: 100)
    end

    if column_exists?(:geo_nodes, :minimum_reverification_interval)
      change_column_default(:geo_nodes, :minimum_reverification_interval, from: 90, to: 7)
    end

    return unless column_exists?(:geo_nodes, :container_repositories_max_capacity)

    change_column_default(:geo_nodes, :container_repositories_max_capacity, from: 2, to: 10)
  end
end
