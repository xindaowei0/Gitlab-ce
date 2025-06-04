# frozen_string_literal: true

require_relative '../../tooling/danger/database'
require_relative '../../tooling/danger/migration_irreversible_data_changes'

module Danger
  class Database < ::Danger::Plugin
    # Put the helper code somewhere it can be tested
    include Tooling::Danger::Database
    include Tooling::Danger::MigrationIrreversibleDataChanges
  end
end
