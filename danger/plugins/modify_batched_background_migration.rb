# frozen_string_literal: true

require_relative '../../tooling/danger/batched_background_migration_warnings'

module Danger
  class ModifyBatchedBackgroundMigration < ::Danger::Plugin
    # Put the helper code somewhere it can be tested
    include Tooling::Danger::BatchedBackgroundMigrationWarnings
  end
end
