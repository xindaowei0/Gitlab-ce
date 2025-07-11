# frozen_string_literal: true

require 'rubocop_spec_helper'
require_relative '../../../../rubocop/cop/search/avoid_checking_finished_on_invalid_migrations'

RSpec.describe RuboCop::Cop::Search::AvoidCheckingFinishedOnInvalidMigrations, feature_category: :global_search do
  context 'when an obsolete migration is used with migration_has_finished?' do
    it 'flags it as an offense' do
      expect_offense <<~RUBY
        return if Elastic::DataMigrationService.migration_has_finished?(:backfill_archived_on_issues)
                  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Migration is obsolete and can not be used with `migration_has_finished?`.
      RUBY
    end
  end

  context 'when a non-existing migration is used with migration_has_finished?' do
    it 'flags it as an offense' do
      expect_offense <<~RUBY
        return if Elastic::DataMigrationService.migration_has_finished?(:non_existing_migration)
                  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Migration does not exist and can not be used with `migration_has_finished?`.
      RUBY
    end
  end

  context 'when a valid migration is used with migration_has_finished?' do
    it 'does not flag it as an offense' do
      expect_no_offenses <<~RUBY
        return if Elastic::DataMigrationService.migration_has_finished?(:backfill_work_items_incorrect_data)
      RUBY
    end
  end

  context 'when an obsolete migration (that was documented) is used' do
    it 'flags it as an offense' do
      expect_offense <<~RUBY
        return if Elastic::DataMigrationService.migration_has_finished?(:apply_max_analyzed_offset)
                  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Migration is obsolete and can not be used with `migration_has_finished?`.
      RUBY
    end
  end

  context 'when migration_has_finished? method is called on another class' do
    it 'does not flag it as an offense' do
      expect_no_offenses <<~RUBY
        return if Klass.migration_has_finished?(:backfill_archived_on_issues)
      RUBY
    end
  end
end
