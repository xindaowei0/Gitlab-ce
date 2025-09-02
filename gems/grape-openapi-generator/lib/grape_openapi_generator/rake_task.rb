require 'rake'
require 'grape_openapi_generator'

namespace :grape do
  namespace :openapi do
    desc "Generate OpenAPI 3.0 specification from Grape API"
    task :generate => :environment do
      # Find all Grape API classes
      api_classes = find_grape_apis

      if api_classes.empty?
        puts "No Grape API classes found"
        exit 1
      end

      api_classes.each do |api_class|
        puts "Generating OpenAPI spec for #{api_class.name}..."

        output_file = "openapi_#{api_class.name.underscore}.json"
        GrapeOpenapiGenerator.generate(api_class, output_path: output_file)
      end
    end

    private

    def find_grape_apis
      # Load all API files
      Dir[Rails.root.join('app', 'api', '**', '*.rb')].each { |file| require file }

      # Find all classes that inherit from Grape::API
      ObjectSpace.each_object(Class).select { |klass| klass < Grape::API }
    end
  end
end