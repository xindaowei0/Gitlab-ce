# frozen_string_literal: true

require 'spec_helper'
require 'rails/generators/testing/assertions'

if ::Gitlab.next_rails?
  require 'rails/generators/testing/behavior'
else
  require 'rails/generators/testing/behaviour'
end

RSpec.describe Migration::AddBigintColumnsGenerator, feature_category: :database do
  include Rails::Generators::Testing::Behaviour
  include Rails::Generators::Testing::Assertions
  include FileUtils

  tests described_class
  destination File.expand_path('tmp', __dir__)

  before do
    prepare_destination
    allow(Gitlab).to receive(:current_milestone).and_return('16.6')
  end

  after do
    rm_rf(destination_root)
  end

  let(:connection) { ApplicationRecord.connection }

  context 'for table without ID columns' do
    before do
      connection.execute <<~SQL
        CREATE TABLE #{table_name} (
          id bigserial PRIMARY KEY
        )
      SQL

      allow_next_instance_of(described_class) do |generator|
        allow(generator).to receive(:migration_number_in_past).and_return(version)
      end

      run_generator ['migration:add_bigint_columns', table_name, '--migration_number=20230704233431']
    end

    after do
      connection.execute("DROP TABLE #{table_name}")
    end

    let(:table_name) { '_test_bigint_table' }
    let(:version) { 20230704233430 }

    it 'does not generate new migration to create bigint columns' do
      assert_no_file("#{version}_initialize_conversion_of__to_bigint.rb")
    end
  end

  context 'for table with ID columns' do
    before do
      connection.execute <<~SQL
        CREATE TABLE #{table_name} (
          id serial PRIMARY KEY,
          user_id integer,
          traversal_ids integer[]
        )
      SQL

      allow_next_instance_of(described_class) do |generator|
        allow(generator).to receive(:migration_number_in_past).and_return(version)
      end

      run_generator ['migration:add_bigint_columns', table_name, '--migration_number=20230704233431']
    end

    after do
      connection.execute("DROP TABLE #{table_name}")
    end

    let(:table_name) { '_test_int_table' }
    let(:version) { 20230704233430 }
    let(:expected_bigint_initialization_file) { load_expected_file('my_batched_migration_spec.txt') }

    it 'generates new migration to create bigint columns' do
      assert_file("db/migrations/#{version}_initialize_conversion_of_#{table_name}_to_bigint.rb") do
        |bigint_initialization_file|
        # Regex is used to match the dynamically generated 'milestone' in the migration
        expect(bigint_initialization_file).to match(/#{expected_bigint_initialization_file}/)
      end
    end
  end
end
