module GrapeOpenapiGenerator
  class Generator
    attr_reader :api_class, :options

    def initialize(api_class, options = {})
      @api_class = api_class
      @options = options
    end

    def generate
      # Parse the Grape API
      parser = Parser.new(@api_class)
      routes_data = parser.parse

      # Build the OpenAPI specification
      builder = Builder.new(routes_data)
      spec = builder.build

      # Output the specification
      output_spec(spec)

      spec
    end

    private

    def output_spec(spec)
      output_path = options[:output_path] || GrapeOpenapiGenerator.configuration.output_path
      output_format = options[:output_format] || GrapeOpenapiGenerator.configuration.output_format

      case output_format
      when :yaml
        File.write(output_path, spec.to_yaml)
      else
        File.write(output_path, JSON.pretty_generate(spec))
      end

      puts "OpenAPI specification generated: #{output_path}"
    end
  end
end