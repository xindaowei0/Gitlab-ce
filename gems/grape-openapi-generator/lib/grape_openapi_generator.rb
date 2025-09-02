require 'grape'
require 'active_support/core_ext/string'
require 'active_support/core_ext/hash'
require 'json'
require 'yaml'

require_relative 'grape_openapi_generator/version'
require_relative 'grape_openapi_generator/configuration'
require_relative 'grape_openapi_generator/parser'
require_relative 'grape_openapi_generator/builder'
require_relative 'grape_openapi_generator/generator'
require_relative 'grape_openapi_generator/generators/entity'

module GrapeOpenapiGenerator
  class << self
    attr_writer :configuration

    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def generate(api_class, options = {})
      Generator.new(api_class, options).generate
    end
  end
end
