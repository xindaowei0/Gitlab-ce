# frozen_string_literal: true

require_relative 'helpers/reviewer_roulette'

module Keeps
  # This is an implementation of ::Gitlab::Housekeeper::Keep.
  # This updates table_size dictionary entries of gitlab databases.
  #
  # You can run it individually with:
  #
  # ```
  # bundle exec gitlab-housekeeper -d -k Keeps::UpdateTableSizes
  # ```
  class UpdateTableSizes < ::Gitlab::Housekeeper::Keep
    FALLBACK_REVIEWER_FEATURE_CATEGORY = 'database'

    def each_change
      existing_large_tables = Gitlab::Database::Dictionary.large_tables.map(&:table_name)

      tables_to_update = (large_tables - existing_large_tables)
      return unless tables_to_update.any?

      change = build_change(tables_to_update)
      change.changed_files = []

      tables_to_update.each do |table_name|
        change.changed_files << update_dictionary_file(table_name, 'large')
      end

      yield(change)
    end

    private

    def build_change(table_names)
      change = ::Gitlab::Housekeeper::Change.new
      change.title = "Update table_size database dictionary entries".truncate(70, omission: '')
      change.identifiers = change_identifiers
      change.changelog_type = 'added'
      change.labels = labels
      change.reviewers = reviewer('maintainer::database')

      change.description = <<~MARKDOWN
      Updates database dictionary entries of for `#{table_names.join(', ')}`

      You can read more about our process to classify table size in
      https://docs.gitlab.com/ee/development/database/large_tables_limitations.html.

      Verify this MR as it was automatically created by `gitlab-housekeeper`.
      MARKDOWN

      change
    end

    def update_dictionary_file(table_name, size)
      dictionary_path = File.join('db', 'docs', "#{table_name}.yml")
      dictionary = begin
        YAML.safe_load_file(dictionary_path)
      rescue StandardError
        {}
      end

      dictionary['table_size'] = size
      File.write(dictionary_path, dictionary.to_yaml)

      dictionary_path
    end

    def labels
      [
        'database',
        'group::database',
        'housekeeping',
        'maintenance::workflow'
      ]
    end

    def change_identifiers
      date = Date.current
      [self.class.name.demodulize, date.year.to_s, date.month.to_s]
    end

    def large_tables
      with_shared_connection do
        Gitlab::Database::PostgresTableSize.large.map(&:table_name)
      end
    end

    def over_limit_tables
      with_shared_connection do
        Gitlab::Database::PostgresTableSize.over_limit.map(&:table_name)
      end
    end

    def with_shared_connection(&block)
      Gitlab::Database::SharedModel.using_connection(connection, &block)
    end

    def connection
      Gitlab::Database::PostgresTableSize.connection
    end

    def reviewer(role)
      roulette.random_reviewer_for(role)
    end

    def roulette
      @roulette ||= Keeps::Helpers::ReviewerRoulette.new
    end
  end
end
