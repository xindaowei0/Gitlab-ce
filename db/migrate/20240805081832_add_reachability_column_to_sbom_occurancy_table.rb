# frozen_string_literal: true

class AddReachabilityColumnToSbomOccurancyTable < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  def change
    add_column :sbom_occurrences, :reachability, :smallint
  end
end
