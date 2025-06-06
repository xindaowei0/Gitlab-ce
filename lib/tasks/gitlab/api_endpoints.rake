# frozen_string_literal: true

namespace :gitlab do
  namespace :api do
    desc 'Extract all API endpoints from Grape framework'
    task extract_endpoints: :environment do
      puts "Extracting API endpoints from GitLab API..."

      require_relative '../../gitlab/api_endpoints_extractor'

      extractor = Gitlab::ApiEndpointsExtractor.new
      endpoints = extractor.extract

      # Print the endpoints in a formatted way
      endpoints.each do |endpoint|
        puts "#{endpoint[:method].ljust(7)} #{endpoint[:path].ljust(80)} #{endpoint[:params]}"
      end

      puts "\nTotal endpoints: #{endpoints.size}"
    end

    desc 'Save all API endpoints to a JSON file'
    task save_endpoints_to_json: :environment do
      require 'json'
      require_relative '../../gitlab/api_endpoints_extractor'

      extractor = Gitlab::ApiEndpointsExtractor.new
      endpoints = extractor.extract

      output_file = ENV['OUTPUT_FILE'] || 'api_endpoints.json'
      File.write(output_file, JSON.pretty_generate(endpoints))

      puts "Saved #{endpoints.size} endpoints to #{output_file}"
    end

    desc 'Save all API endpoints to a CSV file'
    task save_endpoints_to_csv: :environment do
      require 'csv'
      require_relative '../../gitlab/api_endpoints_extractor'

      extractor = Gitlab::ApiEndpointsExtractor.new
      endpoints = extractor.extract

      output_file = ENV['OUTPUT_FILE'] || 'api_endpoints.csv'

      CSV.open(output_file, 'w') do |csv|
        csv << ['Method', 'Path', 'Params', 'Feature Category', 'Description']

        endpoints.each do |endpoint|
          csv << [
            endpoint[:method],
            endpoint[:path],
            endpoint[:params].to_s,
            endpoint[:feature_category],
            endpoint[:description]
          ]
        end
      end

      puts "Saved #{endpoints.size} endpoints to #{output_file}"
    end

    desc 'Save API endpoints as an OpenAPI 3.0 schema JSON file'
    task save_endpoints_to_openapi: :environment do
      require 'json'
      require_relative '../../gitlab/api_endpoints_extractor'

      extractor = Gitlab::ApiEndpointsExtractor.new
      openapi = extractor.to_openapi

      output_file = ENV['OUTPUT_FILE'] || 'api_openapi.json'
      File.write(output_file, JSON.pretty_generate(openapi))

      puts "Saved OpenAPI schema to #{output_file}"
    end

    desc 'Save API endpoints as an OpenAPI 3.0 schema YAML file'
    task save_endpoints_to_openapi_yaml: :environment do
      require 'yaml'
      require_relative '../../gitlab/api_endpoints_extractor'

      extractor = Gitlab::ApiEndpointsExtractor.new
      openapi = extractor.to_openapi

      output_file = ENV['OUTPUT_FILE'] || 'api_openapi.yaml'
      File.write(output_file, YAML.dump(openapi.deep_stringify_keys))

      puts "Saved OpenAPI schema to #{output_file}"
    end
  end
end
