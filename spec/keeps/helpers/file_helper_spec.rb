# frozen_string_literal: true

require 'spec_helper'
require './keeps/helpers/file_helper'

RSpec.describe Keeps::Helpers::FileHelper, feature_category: :tooling do
  let(:helper) { described_class }
  let(:path_two) { 'fake_path/fake_migration_one.rb' }
  let(:unparsed_file) do
    <<~RUBY
      # frozen_string_literal: true

      # See https://docs.gitlab.com/ee/development/migration_style_guide.html
      # for more information on how to write migrations for GitLab.

      class AddColToProjects < Gitlab::Database::Migration[2.2]
        # When using the methods "add_concurrent_index" or "remove_concurrent_index"
        # you must disable the use of transactions
        # as these methods can not run in an existing transaction.
        # When using "add_concurrent_index" or "remove_concurrent_index" methods make sure
        # that either of them is the _only_ method called in the migration,
        # any other changes should go in a separate migration.
        # This ensures that upon failure _only_ the index creation or removing fails
        # and can be retried or reverted easily.
        #
        # To disable transactions uncomment the following line and remove these
        # comments:
        # disable_ddl_transaction!
        #
        # Configure the `gitlab_schema` to perform data manipulation (DML).
        # Visit: https://docs.gitlab.com/ee/development/database/migrations_for_multiple_databases.html
        # restrict_gitlab_migration gitlab_schema: :gitlab_main

        # Add dependent 'batched_background_migrations.queued_migration_version' values.
        # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []
        milestone '16.11'

        def change
          add_column :projects, :bool_col, :boolean, default: false, null: false
        end
      end
    RUBY
  end

  before do
    allow(File).to receive(:read).and_call_original
    allow(File).to receive(:read).with(path).and_return(unparsed_file)
    allow(File).to receive(:write)
  end

  describe '#rewrite_content_for' do
    context 'when striping comments from file' do
      let(:path) { 'fake_path/fake_migration_one.rb' }
      let(:content) do
        <<~RUBY
          disable_ddl_transaction!

            def up
              add_column :projects, :bool_col, :boolean, default: false, null: false
            end

            def down
              remove_column :projects, :bool_col, if_exists: true
            end
        RUBY
      end

      let(:parsed_file) do
        <<~RUBY
          # frozen_string_literal: true

          class AddColToProjects < Gitlab::Database::Migration[2.2]

            milestone '16.11'

            disable_ddl_transaction!

            def up
              add_column :projects, :bool_col, :boolean, default: false, null: false
            end

            def down
              remove_column :projects, :bool_col, if_exists: true
            end

          end
        RUBY
      end

      it 'returns all the files mentioned in the diff' do
        expect(helper.new(path).rewrite_content_for(:change, content, true)).to eq(parsed_file)
      end
    end

    context 'when keeping comments in the file' do
      let(:path) { 'fake_path/fake_migration_two.rb' }
      let(:content) do
        <<~RUBY
          disable_ddl_transaction!

            def up
              add_column :projects, :bool_col, :boolean, default: false, null: false
            end

            def down
              remove_column :projects, :bool_col, if_exists: true
            end
        RUBY
      end

      let(:parsed_file) do
        <<~RUBY
          # frozen_string_literal: true

          # See https://docs.gitlab.com/ee/development/migration_style_guide.html
          # for more information on how to write migrations for GitLab.

          class AddColToProjects < Gitlab::Database::Migration[2.2]
            # When using the methods "add_concurrent_index" or "remove_concurrent_index"
            # you must disable the use of transactions
            # as these methods can not run in an existing transaction.
            # When using "add_concurrent_index" or "remove_concurrent_index" methods make sure
            # that either of them is the _only_ method called in the migration,
            # any other changes should go in a separate migration.
            # This ensures that upon failure _only_ the index creation or removing fails
            # and can be retried or reverted easily.
            #
            # To disable transactions uncomment the following line and remove these
            # comments:
            # disable_ddl_transaction!
            #
            # Configure the `gitlab_schema` to perform data manipulation (DML).
            # Visit: https://docs.gitlab.com/ee/development/database/migrations_for_multiple_databases.html
            # restrict_gitlab_migration gitlab_schema: :gitlab_main

            # Add dependent 'batched_background_migrations.queued_migration_version' values.
            # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []
            milestone '16.11'

            disable_ddl_transaction!

            def up
              add_column :projects, :bool_col, :boolean, default: false, null: false
            end

            def down
              remove_column :projects, :bool_col, if_exists: true
            end

          end
        RUBY
      end

      it 'returns all the files mentioned in the diff' do
        expect(helper.new(path).rewrite_content_for(:change, content, false)).to eq(parsed_file)
      end
    end
  end
end
