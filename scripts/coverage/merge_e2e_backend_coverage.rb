#!/usr/bin/env ruby
# frozen_string_literal: true

require 'json'
require 'fileutils'

# Script to convert Coverband E2E backend coverage to LCOV format and merge with RSpec coverage
#
# Coverband JSON format:
# {
#   "spec_location" => {
#     "app/models/user.rb" => { "1" => "5", "2" => "10", "3" => "0" },
#     "app/controllers/application_controller.rb" => { "1" => "3", "5" => "2" }
#   }
# }
#
# LCOV format:
# TN:
# SF:app/models/user.rb
# DA:1,5
# DA:2,10
# DA:3,0
# end_of_record

class CoverbandToLcov
  def initialize(coverage_files_glob)
    @coverage_files = Dir.glob(coverage_files_glob)
    @output_dir = 'coverage-e2e-backend'
    @output_file = "#{@output_dir}/coverage.lcov"
  end

  def convert
    puts "Searching for E2E Coverband coverage files: #{@coverage_files.length} found"

    if @coverage_files.empty?
      warn_no_files
      return
    end

    # Merge all coverage data
    merged_coverage = merge_coverage_files

    if merged_coverage.empty?
      puts "No coverage data found in files"
      return
    end

    # Ensure output directory exists
    FileUtils.mkdir_p(@output_dir)

    # Write LCOV file
    write_lcov(merged_coverage)

    puts "E2E backend coverage converted to LCOV: #{@output_file}"
  end

  private

  def merge_coverage_files
    merged = {}

    @coverage_files.each do |file|
      puts "Processing: #{file}"
      data = JSON.parse(File.read(file))

      # data is { "spec_location" => { "file.rb" => { "line" => "hits" } } }
      data.each_value do |file_coverage|
        file_coverage.each do |filepath, line_data|
          merged[filepath] ||= {}

          # Merge line hits (sum execution counts)
          line_data.each do |line_num, hits|
            line = line_num.to_i
            count = hits.to_i
            merged[filepath][line] = (merged[filepath][line] || 0) + count
          end
        end
      end
    end

    merged
  end

  def write_lcov(coverage_data)
    File.open(@output_file, 'w') do |f|
      coverage_data.each do |filepath, line_data|
        # Normalize file path (remove leading ./)
        normalized_path = filepath.sub(%r{^\./}, '')

        f.puts "TN:"
        f.puts "SF:#{normalized_path}"

        # Sort lines and write DA records
        line_data.keys.sort.each do |line_num|
          hits = line_data[line_num]
          f.puts "DA:#{line_num},#{hits}"
        end

        # LF: number of instrumented lines
        f.puts "LF:#{line_data.size}"

        # LH: number of lines with non-zero execution count
        lines_hit = line_data.values.count { |hits| hits > 0 }
        f.puts "LH:#{lines_hit}"

        f.puts "end_of_record"
      end
    end
  end

  def warn_no_files
    warn "Warning: No E2E Coverband coverage files found."
    warn "This could mean:"
    warn "  - E2E tests did not run"
    warn "  - COVERBAND_ENABLED was not set during E2E test execution"
    warn "  - Tests did not exercise any backend code"
    warn "  - Coverage collection failed during test execution"
    warn "Exiting without generating coverage report."
  end
end

# Main execution
if __FILE__ == $PROGRAM_NAME
  coverage_glob = ARGV[0] || 'qa/tmp/coverband-coverage-*.json'
  converter = CoverbandToLcov.new(coverage_glob)
  converter.convert
end
