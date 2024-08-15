# frozen_string_literal: true

unless Rails.env.production?
  require 'grape-swagger/rake/oapi_tasks'
  GrapeSwagger::Rake::OapiTasks.new('::API::API')
end

namespace :gitlab do
  require 'logger'

  namespace :openapi do
    task :validate do
      raise 'This task cannot be run in the production environment' if Rails.env.production?

      success = system('yarn swagger:validate doc/api/openapi/openapi_v2.yaml')
      abort('Validation of swagger document failed') unless success
    end

    task :generate do
      raise 'This task cannot be run in the production environment' if Rails.env.production?

      ENV['store'] = 'tmp/openapi.json'
      Rake::Task["oapi:fetch"].invoke(['openapi.json'])

      yaml_content = Gitlab::Json.parse(File.read('tmp/openapi_swagger_doc.json')).to_yaml

      File.write("doc/api/openapi/openapi_v2.yaml", yaml_content)
    end

    desc 'GitLab | OpenAPI | Check if OpenAPI docs for REST API are up to date'
    task :check_docs do
      raise 'This task cannot be run in the production environment' if Rails.env.production?

      ENV['store'] = 'tmp/openapi.json'
      Rake::Task["oapi:fetch"].invoke(['openapi.json'])

      date_matcher = /'\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z'/
      default_date = "'2024-02-15T22:37:40.958Z'"

      expected_docs = Gitlab::Json.parse(File.read('tmp/openapi_swagger_doc.json')).to_yaml
      actual_docs = File.read('doc/api/openapi/openapi_v2.yaml')

      if expected_docs.gsub(date_matcher, default_date) == actual_docs.gsub(date_matcher, default_date)
        puts "OpenAPI documentation is up to date."
      else
        format_output('OpenAPI documentation is outdated! Please update it by running ' \
          '`bundle exec rake gitlab:openapi:generate`.')
        abort
      end
    end

    task generate_and_check: [:generate, :validate]
  end
end
