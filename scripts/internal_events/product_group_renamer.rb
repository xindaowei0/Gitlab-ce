# frozen_string_literal: true

require 'json'
PRODUCT_GROUPS_SCHEMA_PATH = 'config/metrics/schema/product_groups.json'
ALL_METRIC_AND_EVENT_DEFINITIONS_GLOB = "{ee/,}config/{metrics/*,events}/*.yml"

class ProductGroupRenamer
  def initialize(schema_path, definitions_glob)
    @schema_path = schema_path
    @definitions_glob = definitions_glob
  end

  def rename_product_group(old_name, new_name)
    # Rename the product group in the schema

    product_group_schema = JSON.parse(File.read(@schema_path))

    product_group_schema["enum"].delete(old_name)
    product_group_schema["enum"].push(new_name) unless product_group_schema["enum"].include?(new_name)
    product_group_schema["enum"].sort!

    File.write(@schema_path, "#{JSON.pretty_generate(product_group_schema)}\n")

    # Rename product group in all metric and event definitions
    number_of_updated_definitions = 0
    Dir.glob(@definitions_glob).each do |file_path|
      file_content = File.read(File.expand_path(file_path))

      new_content = file_content.gsub(/product_group:\s*['"]?#{old_name}['"]?$/, "product_group: #{new_name}")

      if new_content != file_content
        File.write(file_path, new_content)
        number_of_updated_definitions += 1
      end
    end

    puts "Updated #{number_of_updated_definitions} definitions from '#{old_name}' to '#{new_name}'"
  end
end

if $PROGRAM_NAME == __FILE__
  if ARGV.length != 2
    puts "Usage:"
    puts "ruby #{$PROGRAM_NAME} OLD_NAME NEW_NAME"
    exit
  end

  ProductGroupRenamer
    .new(PRODUCT_GROUPS_SCHEMA_PATH, ALL_METRIC_AND_EVENT_DEFINITIONS_GLOB)
    .rename_product_group(ARGV[0], ARGV[1])
end
