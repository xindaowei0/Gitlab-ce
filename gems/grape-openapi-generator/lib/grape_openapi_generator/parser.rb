module GrapeOpenapiGenerator
  class Parser
    attr_reader :api_class, :routes_data

    def initialize(api_class)
      @api_class = api_class
      @routes_data = []
    end

    def parse
      extract_routes
      @routes_data
    end

    private

    def extract_routes
      @api_class.routes.each do |route|
        next if route.path == "/:version/*path" # Skip catch-all routes

        route_info = {
          method: route.request_method.downcase,
          path: normalize_path(route.path),
          description: route.description || extract_description(route),
          summary: extract_summary(route),
          tags: extract_tags(route),
          parameters: extract_parameters(route),
          request_body: extract_request_body(route),
          responses: extract_responses(route),
          security: extract_security(route),
          operation_id: generate_operation_id(route)
        }

        @routes_data << route_info
      end
    end

    def normalize_path(path)
      # Convert Grape path format to OpenAPI format
      # :version -> {version}, :id -> {id}
      path.gsub(/\(\.:format\)/, '').gsub(/:version/, 'v4').gsub(/:(\w+)/, '{\1}')
    end

    def extract_description(route)
      # Try to extract from route settings or namespace settings
      route.settings[:description]&.[](:description) ||
        route.namespace_setting(:description) ||
        ""
    end

    def extract_summary(route)
      route.settings[:description]&.[](:summary) ||
        route.settings[:description]&.[](:description)&.split("\n")&.first ||
        "#{route.request_method} #{route.path}"
    end

    def extract_tags(route)
      tags = []

      # Extract from namespace
      if route.namespace
        namespace = route.namespace.gsub(/^\//, '').split('/').first
        tags << namespace if namespace
      end

      # Extract from route settings
      if route.settings[:description]&.[](:tags)
        tags.concat(Array(route.settings[:description][:tags]))
      end

      tags.uniq.presence || ['default']
    end

    def extract_parameters(route)
      parameters = []

      # Extract declared parameters from Grape
      params = route.params.map do |key, value|
        value[:name] = key
        path_params = route.path.scan(/:(\w+)/).flatten - %w[version format]

        if path_params.include?(key.to_s)
          value.merge(in: 'path')
        else
          value.merge(in: 'query')
        end
      end

      params.map { |p| parameters << build_parameter(p[:name], p) }
      parameters
    end

    def path_parameter?(param_name, path)
      path.include?(":#{param_name}")
    end

    def build_parameter(name, settings)
      o = {
        name: name.to_s,
        required: settings[:required] || false,
        description: settings[:desc] || '',
        in: settings[:in],
        schema: build_schema_from_settings(settings)
      }


      if (example = settings.dig(:documentation, :example))
        o[:examples] = {
          example: {
            summary: "Example",
            value: example
          }
        }
      end

      o
    end

    def build_schema_from_settings(settings)
      o = { type: build_type(settings[:type]) }
      o[:default] = settings[:default] if settings[:default]
      o[:enum] = settings[:values] if settings[:values]
      o
    end

    def build_type(type)
      case type
      when 'String'
        'string'
      when 'Integer'
        'integer'
      when 'DateTime'
        'dateTime'
      else
        type&.downcase
      end
    end

    def extract_request_body(route)
      body_params = {}

      # Extract from declared params
      if route.settings[:declared_params]
        route.settings[:declared_params].each do |param_name, param_settings|
          next unless param_settings[:type] == 'body' || param_settings[:in] == 'body'
          body_params[param_name] = build_schema_from_settings(param_settings)
        end
      end

      # Extract from description params
      if route.settings[:description]&.[](:params)
        route.settings[:description][:params].each do |param_name, param_info|
          if param_info[:in] == 'body'
            body_params[param_name.to_s] = build_schema_from_type(param_info[:type] || 'string')
          end
        end
      end

      return nil if body_params.empty?

      {
        required: true,
        content: {
          'application/json' => {
            schema: {
              type: 'object',
              properties: body_params,
              required: body_params.keys.select { |k|
                route.settings[:declared_params]&.[](k)&.[](:required)
              }
            }
          }
        }
      }
    end

    def extract_responses(route)
      # First, check if an array. As success can be an array of codes, or entities.
      # This is a feature specific to grape-swagger, not grape specifically.
      # All of this should be refactored in to a Response class with a route as its input.
      responses = {}

      if route&.entity.is_a?(Array)
        route.entity.each do |code|
          responses[code[:code]] = {
            description: code[:message] || ''
          }
        end
      else
        if route&.entity&.ancestors&.include?(Grape::Entity)
          ## Handle success via entity
          responses['200'] = {
            description: 'Successful response',
            content: {
              'application/json' => {
                schema: Generators::Entity.new(route.entity, is_array: route.options[:is_array]).to_h
              }
            }
          }
        end
      end

      ## Add all remaining http codes
      # Safety operator here since many don't provide any http codes
      # Should we assume some defaults? Could be dangerous, and incorrect.
      route.settings.dig(:description, :http_codes)&.each do |code|
        responses[code[:code].to_s] = {
          description: code[:message]
        }
      end
      responses
    end

    def extract_security(route)
      security = []

      # Check for authentication requirements
      if route.settings[:auth]
        auth_type = route.settings[:auth][:type] || 'bearer'
        security << { auth_type => [] }
      end

      security.presence
    end

    def generate_operation_id(route)
      method = route.request_method.downcase
      path = route.path.gsub(/[^\w]/, '_').gsub(/_+/, '_').gsub(/^_|_$/, '')
      "#{method}_#{path}"
    end
  end
end
