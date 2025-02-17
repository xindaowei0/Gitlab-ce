# frozen_string_literal: true

if Rails.env.development?
  require 'grape-swagger/rake/oapi_tasks'
  GrapeSwagger::Rake::OapiTasks.new('::API::API')
end

namespace :gitlab do
  require 'logger'

  namespace :openapi do
    task :validate do
      raise 'This task can only be run in the development environment' unless Rails.env.development?

      success = system('yarn swagger:validate doc/api/openapi/openapi_v2.yaml')
      abort('Validation of swagger document failed') unless success
    end

    task :generate do
      raise 'This task can only be run in the development environment' unless Rails.env.development?

      ENV['store'] = 'tmp/openapi.json'
      Rake::Task["oapi:fetch"].invoke(['openapi.json'])

      yaml_content = Gitlab::Json.parse(File.read('tmp/openapi_swagger_doc.json')).to_yaml

      File.write("doc/api/openapi/openapi_v2.yaml", yaml_content)
    end

    task generate_and_check: [:generate, :validate]

    desc 'GitLab | OpenAPI | Check if OpenAPI doc are up to date'
    task check_doc: [:environment, :enable_feature_flags] do
      ENV['store'] = 'tmp/openapi.json'
      Rake::Task["oapi:fetch"].invoke(['openapi.json'])

      current_doc = YAML.load_file('doc/api/openapi/openapi_v2.yaml')
      generated_doc = Gitlab::Json.parse(File.read('tmp/openapi_swagger_doc.json'))

      if current_doc == generated_doc
        puts "OpenAPI documentation is up to date"
      else
        format_output(
          'OpenAPI documentation is outdated! Please update it by running `bin/rake gitlab:openapi:generate`.'
        )
        abort
      end
    end
  end
end
