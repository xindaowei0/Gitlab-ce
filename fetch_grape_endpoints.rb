#!/usr/bin/env ruby
# frozen_string_literal: true

# This script fetches all API endpoints from the GitLab API using the Grape framework
# It outputs the HTTP method, path, and attributes for each endpoint
#
# To use this script:
# 1. Ensure you're in the GitLab application directory
# 2. Run: bundle exec ruby fetch_grape_endpoints.rb
#
# You can also redirect the output to a file:
# bundle exec ruby fetch_grape_endpoints.rb > api_endpoints.txt
#
# Or use the output format options:
# bundle exec ruby fetch_grape_endpoints.rb --format=json > api_endpoints.json
# bundle exec ruby fetch_grape_endpoints.rb --format=csv > api_endpoints.csv
# bundle exec ruby fetch_grape_endpoints.rb --format=openapi > openapi.json
# bundle exec ruby fetch_grape_endpoints.rb --format=openapi-yaml > openapi.yaml

require_relative 'config/environment'
require 'optparse'
require 'json'
require 'csv'
require 'yaml'

class ApiEndpointsFetcher
  def self.run(options = {})
    format = options[:format] || 'text'
    output_file = options[:output_file]

    # Create a new extractor instance
    extractor = Gitlab::ApiEndpointsExtractor.new

    # Get all endpoints
    endpoints = extractor.extract

    # Sort endpoints by path and method for better organization
    endpoints.sort_by! { |e| [e[:path], e[:method]] }

    case format
    when 'json'
      output_json(endpoints)
    when 'csv'
      output_csv(endpoints)
    when 'openapi'
      output_openapi(extractor, format: :json)
    when 'openapi-yaml'
      output_openapi(extractor, format: :yaml)
    else
      output_text(endpoints)
    end
  end

  def self.output_text(endpoints)
    puts "# GitLab API Endpoints"
    puts "# Format: HTTP_METHOD PATH [PARAMS]"
    puts "#"
    puts "# Total endpoints: #{endpoints.size}"
    puts "#"
    puts "# Generated on: #{Time.now}"
    puts "\n"

    endpoints.each do |endpoint|
      puts "#{endpoint[:method].ljust(7)} #{endpoint[:path].ljust(80)} #{format_params(endpoint[:params])}"
    end
  end

  def self.output_json(endpoints)
    puts JSON.pretty_generate(endpoints)
  end

  def self.output_csv(endpoints)
    CSV do |csv|
      csv << ['Method', 'Path', 'Params', 'Feature Category', 'Description']

      endpoints.each do |endpoint|
        csv << [
          endpoint[:method],
          endpoint[:path],
          format_params(endpoint[:params]),
          endpoint[:feature_category],
          endpoint[:description]
        ]
      end
    end
  end

  def self.output_openapi(extractor, format: :json)
    openapi = extractor.to_openapi

    if format == :yaml
      puts YAML.dump(openapi)
    else
      puts JSON.pretty_generate(openapi)
    end
  end

  def self.format_params(params)
    return "" if params.blank?

    params.map do |name, details|
      required = details[:required] ? "required" : "optional"
      type = details[:type] || "any"
      desc = details[:desc] ? " - #{details[:desc]}" : ""

      "#{name}(#{type},#{required})#{desc}"
    end.join(", ")
  end
end

options = {}
OptionParser.new do |opts|
  opts.banner = "Usage: fetch_grape_endpoints.rb [options]"

  opts.on("--format=FORMAT", "Output format: text, json, csv, openapi, or openapi-yaml (default: text)") do |format|
    options[:format] = format
  end

  opts.on("--output=FILE", "Output file (default: stdout)") do |file|
    options[:output_file] = file
  end

  opts.on("-h", "--help", "Show this help message") do
    puts opts
    exit
  end
end.parse!

ApiEndpointsFetcher.run(options)
