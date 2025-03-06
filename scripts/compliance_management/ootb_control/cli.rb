#!/usr/bin/env ruby
# frozen_string_literal: true

require 'optparse'
require 'json'
require 'pathname'
require 'open3'

module OotbControl
  class CLI
    ROOT_DIR = Pathname.new(File.expand_path('../../..', __dir__))

    # File paths for required files
    FIELDS_FILE = ROOT_DIR.join('ee', 'lib', 'compliance_management', 'compliance_requirements', 'project_fields.rb')
    FIELDS_SPEC_FILE = ROOT_DIR.join('ee', 'spec', 'lib', 'compliance_management', 'compliance_requirements',
      'project_fields_spec.rb')
    SCHEMA_FILE = ROOT_DIR.join('ee', 'app', 'validators', 'json_schemas',
      'compliance_requirements_control_expression.json')

    attr_reader :options, :success

    def initialize
      @options = {
        name: nil,
        type: 'boolean',
        description: '',
        method_implementation: nil,
        dry_run: false,
        verbose: false,
        no_format: false
      }
      @success = false

      parse_options
      validate_options
    end

    def run
      begin
        if options[:dry_run]
          preview_changes
          return true
        end

        add_field_to_project_fields
        update_field_mappings
        update_json_schema
        add_test_for_field

        format_files unless options[:no_format]

        @success = true
        puts "Successfully added '#{options[:name]}' field to OOTB Control system."
      rescue StandardError => e
        puts "Error: #{e.message}"
        puts e.backtrace.join("\n") if options[:verbose]
        return false
      end

      true
    end

    private

    def parse_options
      OptionParser.new do |opts|
        opts.banner = "Usage: #{File.basename($PROGRAM_NAME)} [options]"

        opts.on('-n', '--name NAME', 'Field name (required)') do |name|
          options[:name] = name
        end

        opts.on('-t', '--type TYPE', 'Field type (boolean, string, integer) [default: boolean]') do |type|
          options[:type] = type if %w[boolean string integer].include?(type)
        end

        opts.on('-d', '--description DESC', 'Field description') do |desc|
          options[:description] = desc
        end

        opts.on('-m', '--method-implementation CODE', 'Method implementation (Ruby code)') do |impl|
          options[:method_implementation] = impl
        end

        opts.on('--dry-run', 'Preview changes without modifying files') do
          options[:dry_run] = true
        end

        opts.on('--no-format', "Don't run rubocop on modified files") do
          options[:no_format] = true
        end

        opts.on('-v', '--verbose', 'Show verbose output') do
          options[:verbose] = true
        end

        opts.on('-h', '--help', 'Show this help message') do
          puts opts
          exit
        end
      end.parse!
    end

    def validate_options
      raise "Error: Field name is required." if options[:name].nil? || options[:name].empty?

      unless options[:name].match?(/\A[a-z][a-z0-9_]*\z/)
        raise "Error: Field name must start with a letter and contain only lowercase letters, numbers, and underscores."
      end

      return unless options[:method_implementation].nil?

      options[:method_implementation] = 'nil'
    end

    def preview_changes
      puts "=== Dry Run: Preview of Changes ==="

      puts "\n1. New method in ProjectFields:"
      puts method_def.lines.map { |line| "  #{line}" }.join

      puts "\n2. Addition to FIELD_MAPPINGS:"
      puts "  '#{options[:name]}' => :#{method_name}"

      puts "\n3. Test case to be added:"
      test_example = <<~RUBY
        describe '#{options[:name]}' do
          it 'calls #{method_name} with project' do
            expect(described_class).to receive(:#{method_name}).with(project)

            described_class.map_field(project, '#{options[:name]}')
          end
        end
      RUBY
      puts test_example.lines.map { |line| "  #{line}" }.join

      puts "\n4. Schema update:"
      puts "  - Field '#{options[:name]}' will be added to the enum list"
      puts "  - Validation for type '#{options[:type]}' will be added"

      puts "\nNo files will be modified in dry-run mode."
    end

    def method_name
      base_name = options[:name]
      base_name += '?' if options[:type] == 'boolean'
      base_name
    end

    def method_def
      <<~RUBY
        def #{method_name}(project)
          #{options[:method_implementation]}
        end
      RUBY
    end

    def add_field_to_project_fields
      content = File.read(FIELDS_FILE)

      # Look for the end of the last method before the class end
      method_insertion_point = content.rindex(/^\s+end\n\s+end\n\s+end/)
      raise "Could not find insertion point in #{FIELDS_FILE}" unless method_insertion_point

      # Find existing method to determine proper indentation
      indentation_match = content.match(/^\s+def \w+/)
      indentation = indentation_match ? indentation_match[0].match(/^\s+/)[0] : '        '

      # Properly format the new method
      formatted_method = method_def.lines.map { |line| "#{indentation}#{line}" }.join

      # Insert the new method before the final end statements
      new_content = content.dup
      new_content.insert(method_insertion_point, "\n#{formatted_method}\n")

      File.write(FIELDS_FILE, new_content)
      puts "Added method #{method_name} to ProjectFields"
    end

    def update_field_mappings
      content = File.read(FIELDS_FILE)

      # Find the FIELD_MAPPINGS constant
      unless content =~ /FIELD_MAPPINGS\s*=\s*{(.*?)}\s*\.freeze/m
        raise "Could not find FIELD_MAPPINGS in #{FIELDS_FILE}"
      end

      # Get raw entries from the original file
      original_entries = []
      mappings_content = ::Regexp.last_match(1)
      mappings_content.scan(/'[^']+'\s*=>\s*:[^,]+[,]?/) do |match|
        original_entries << match.strip.sub(/,$/, '')
      end

      # Detect base indentation (for FIELD_MAPPINGS line)
      base_indent_match = content.match(/^(\s+)FIELD_MAPPINGS/)
      base_indent = base_indent_match ? base_indent_match[1] : '      '

      # Entry indentation should be 2 spaces more than base
      entry_indent = "#{base_indent}  "

      # Create the new field
      new_field = "'#{options[:name]}' => :#{method_name}"

      # Add new field to entries
      all_entries = original_entries + [new_field]

      # Format entries with consistent indentation and commas
      formatted_entries = all_entries.map { |entry| "#{entry_indent}#{entry}" }

      # Create the formatted constant with proper indentation
      formatted_constant = [
        "#{base_indent}FIELD_MAPPINGS = {",
        formatted_entries.join(",\n"),
        "#{base_indent}}.freeze"
      ].join("\n")

      # Replace the mapping in the file
      new_content = content.sub(/^\s*FIELD_MAPPINGS\s*=\s*{.*?}\s*\.freeze/m, formatted_constant)

      File.write(FIELDS_FILE, new_content)
      puts "Added '#{options[:name]}' => :#{method_name} to FIELD_MAPPINGS"
    end

    def update_json_schema
      raise "Schema file not found at #{SCHEMA_FILE}" unless File.exist?(SCHEMA_FILE)

      schema_content = File.read(SCHEMA_FILE)
      ends_with_newline = schema_content.end_with?("\n")

      schema = JSON.parse(schema_content)

      # Add the field to the field enum if it exists
      unless schema["properties"] && schema["properties"]["field"] && schema["properties"]["field"]["enum"]
        raise "Unexpected schema structure in #{SCHEMA_FILE}"
      end

      unless schema["properties"]["field"]["enum"].include?(options[:name])
        schema["properties"]["field"]["enum"] << options[:name]
      end

      # Add conditional validation based on field type
      case options[:type]
      when 'boolean'
        add_boolean_field_to_schema(schema, options[:name])
      when 'integer'
        add_integer_field_to_schema(schema, options[:name])
      when 'string'
        add_string_field_to_schema(schema, options[:name])
      end

      # Write the updated schema back to the file with proper newline at the end
      json_output = JSON.pretty_generate(schema)
      json_output += "\n" if ends_with_newline && !json_output.end_with?("\n")

      File.write(SCHEMA_FILE, json_output)
      puts "Updated JSON schema with '#{options[:name]}' field"
    end

    def add_boolean_field_to_schema(schema, field_name)
      # Find existing boolean condition or create new one
      boolean_condition = schema["allOf"].find do |condition|
        condition["if"] &&
          condition["if"]["properties"] &&
          condition["if"]["properties"]["field"] &&
          condition["if"]["properties"]["field"]["enum"] &&
          condition["if"]["properties"]["field"]["enum"].any? { |f| f.match?(/_running$|_approval$|_protected$/) }
      end

      if boolean_condition
        # Add field to existing boolean condition
        boolean_condition["if"]["properties"]["field"]["enum"] << field_name
      else
        # Create new boolean condition
        schema["allOf"] << {
          "if" => {
            "properties" => {
              "field" => {
                "enum" => [field_name]
              }
            }
          },
          "then" => {
            "properties" => {
              "value" => {
                "type" => "boolean"
              },
              "operator" => {
                "enum" => ["="]
              }
            }
          }
        }
      end
    end

    def add_integer_field_to_schema(schema, field_name)
      # Find existing number condition or create new one
      number_condition = schema["allOf"].find do |condition|
        condition["if"] &&
          condition["if"]["properties"] &&
          condition["if"]["properties"]["field"] &&
          condition["if"]["properties"]["field"]["enum"] &&
          condition["if"]["properties"]["field"]["enum"].any? { |f| f.include?('approvals_required') }
      end

      if number_condition
        # Add field to existing number condition
        number_condition["if"]["properties"]["field"]["enum"] << field_name
      else
        # Create new number condition
        schema["allOf"] << {
          "if" => {
            "properties" => {
              "field" => {
                "enum" => [field_name]
              }
            }
          },
          "then" => {
            "properties" => {
              "value" => {
                "type" => "number"
              },
              "operator" => {
                "enum" => ["="]
              }
            }
          }
        }
      end
    end

    def add_string_field_to_schema(schema, field_name)
      # Create new string condition
      schema["allOf"] << {
        "if" => {
          "properties" => {
            "field" => {
              "enum" => [field_name]
            }
          }
        },
        "then" => {
          "properties" => {
            "value" => {
              "type" => "string"
            },
            "operator" => {
              "enum" => ["="]
            }
          }
        }
      }
    end

    def add_test_for_field
      content = File.read(FIELDS_SPEC_FILE)

      # Update the field list assertion with proper formatting
      if content =~ /(expect\(described_class::FIELD_MAPPINGS\.keys\)\.to contain_exactly\()([^)]*?)(\))/m
        prefix = ::Regexp.last_match(1)
        fields = ::Regexp.last_match(2)
        suffix = ::Regexp.last_match(3)

        # Determine proper indentation
        field_indent_match = fields.match(/^(\s+)'/)
        field_indent = field_indent_match ? field_indent_match[1] : '        '

        # Make sure each field has a comma after it except the last one
        cleaned_fields = []
        field_lines = fields.split("\n").map(&:strip).reject(&:empty?)

        field_lines.each_with_index do |line, index|
          line = line.sub(/,$/, '') # Remove any existing comma
          line = "#{line}," unless index == field_lines.length - 1 # Add comma to all but last
          cleaned_fields << "#{field_indent}#{line}"
        end

        # Add our new field to the list with proper formatting
        new_fields = "#{cleaned_fields.join("\n")},\n#{field_indent}'#{options[:name]}'"

        content = content.sub(/(expect\(described_class::FIELD_MAPPINGS\.keys\)\.to contain_exactly\()([^)]*?)(\))/m,
          "#{prefix}\n#{new_fields}\n#{field_indent}#{suffix}")
      end

      # Find where to add the new test block
      test_section_match = content.match(/describe '([^']+)' do.*?end\s+end/m)
      if test_section_match
        # Determine correct indentation for the test section
        section_indent_match = content.match(/^(\s+)describe '[^']+' do/)
        section_indent = section_indent_match ? section_indent_match[1] : '    '

        # Create a properly indented test block with consistent spacing
        indented_test_block = <<~RUBY.gsub(/^/, section_indent)
          describe '#{options[:name]}' do
            it 'calls #{method_name} with project' do
              expect(described_class).to receive(:#{method_name}).with(project)

              described_class.map_field(project, '#{options[:name]}')
            end
          end
        RUBY

        # Find where to insert the test block
        last_test_section = content.scan(/describe '[^']+' do.*?end\s+end/m).last
        if last_test_section
          # Insert the new test after the last test section
          content = content.sub(last_test_section, "#{last_test_section}\n\n#{indented_test_block}")
        else
          # If we couldn't find a suitable insertion point, append to the end of the describe '.map_field' block
          content = content.sub(/(describe '\.map_field' do.*?)(\s*end\s*end\s*$)/m, "\\1\n\n#{indented_test_block}\\2")
        end
      else
        # Fallback - try to place it in a reasonable location
        indented_test_block = "    describe '#{options[:name]}' do\n      it 'calls #{method_name} with project' do\n        expect(described_class).to receive(:#{method_name}).with(project)\n\n        described_class.map_field(project, '#{options[:name]}')\n      end\n    end"
        content = content.sub(/(describe '\.map_field' do.*?)(\s*end\s*end\s*$)/m, "\\1\n\n#{indented_test_block}\\2")
      end

      File.write(FIELDS_SPEC_FILE, content)
      puts "Added test for '#{options[:name]}' field"
    end

    def format_files
      modified_files = [FIELDS_FILE, FIELDS_SPEC_FILE].select { |f| File.exist?(f) }

      return unless modified_files.any?

      puts "Running RuboCop on modified files..."

      cmd = "bundle exec rubocop -A #{modified_files.join(' ')}"
      stdout, stderr, status = Open3.capture3(cmd)

      if status.success?
        puts "Files formatted successfully."
      else
        puts "Warning: RuboCop encountered issues:"
        puts stderr unless stderr.empty?
        puts stdout unless stdout.empty?
      end
    end
  end
end

# Main execution
if __FILE__ == $PROGRAM_NAME
  cli = OotbControl::CLI.new
  exit(cli.run ? 0 : 1)
end
