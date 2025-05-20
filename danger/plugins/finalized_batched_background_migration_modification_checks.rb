# frozen_string_literal: true

require_relative '../../tooling/danger/finalized_batched_background_migration_check_helper'

module Danger
  class FinalizedBatchedBackgroundMigrationModificationChecks < ::Danger::Plugin
    # Put the helper code somewhere it can be tested
    include Tooling::Danger::FinalizedBatchedBackgroundMigrationCheckHelper
  end
end
