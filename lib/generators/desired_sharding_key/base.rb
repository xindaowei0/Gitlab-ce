# frozen_string_literal: true

require 'rails/generators/active_record'

module DesiredShardingKey
  class Base < ActiveRecord::Generators::Base
    source_root File.expand_path('templates', __dir__)

    class_option :table_name, type: :string, required: true, desc: "Table the sharding key is being added to"
    class_option :column_name, type: :string, required: true, desc: "Name of the sharding key column"

    def validate!
      raise ArgumentError, "table_name is required" unless table_name.present?
      raise ArgumentError, "column_name is required" unless column_name.present?
    end

    private

    # Copied from Rails::Generators::Migration
    def migration_template(source, destination, config = {})
      set_migration_assigns!(destination)
      context = instance_eval("binding")

      dir, base = File.split(destination)
      numbered_destination = File.join(dir, ["%migration_number%", base].join("_"))

      file = create_migration numbered_destination, nil, config do
        ERB.new(Keeps::BackfillDesiredShardingKeySmallTable::TEMPLATES[source], trim_mode: "-", eoutvar: "@output_buffer").result(context)
      end
      Rails::Generators.add_generated_file(file)
    end

    def table_name
      options[:table_name]
    end

    def column_name
      options[:column_name]
    end
  end
end
