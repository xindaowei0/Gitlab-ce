# frozen_string_literal: true

module Gitlab
  # ApiEndpointsExtractor extracts all Grape API endpoints from GitLab API
  #
  # This class provides methods to extract details about all API endpoints,
  # including HTTP method, path, parameters, and other metadata.
  class ApiEndpointsExtractor
    # Extract all API endpoints from the API::API Grape application
    #
    # @return [Array<Hash>] Array of endpoint details with method, path, and parameters
    def extract
      # Ensure API routes are compiled
      API::API.compile!

      # Get all API endpoints
      routes = RequestEndpoints.all_api_endpoints

      routes.map do |route|
        # Extract endpoint details
        extract_endpoint_details(route)
      end
    end

    # Generate OpenAPI 3.0 documentation for all API endpoints
    #
    # @return [Hash] OpenAPI 3.0 documentation
    def to_openapi
      endpoints = extract

      # Create the base OpenAPI structure
      openapi = {
        openapi: '3.0.1',
        info: {
          title: 'GitLab API',
          version: 'v4',
          description: 'An OpenAPI definition for the GitLab REST API.',
          termsOfService: 'https://about.gitlab.com/terms/',
          license: {
            name: 'CC BY-SA 4.0',
            url: 'https://gitlab.com/gitlab-org/gitlab/-/blob/master/LICENSE'
          }
        },
        servers: [
          {
            url: 'https://gitlab.com/api/v4'
          }
        ],
        security: [
          { ApiKeyAuth: [] }
        ],
        tags: extract_tags(endpoints),
        paths: extract_paths(endpoints),
        components: {
          schemas: {},
          securitySchemes: {
            ApiKeyAuth: {
              type: 'apiKey',
              in: 'header',
              name: 'Private-Token'
            }
          }
        }
      }

      openapi
    end

    private

    # Extract tags from endpoints for OpenAPI schema
    #
    # @param endpoints [Array<Hash>] List of endpoints
    # @return [Array<Hash>] List of tags for OpenAPI schema
    def extract_tags(endpoints)
      # Group endpoints by first path segment
      tags = endpoints.map do |endpoint|
        path_segments = endpoint[:path].split('/')
        # Use the first meaningful segment (after /api/v4)
        tag_name = path_segments[3] || 'general'
        tag_name
      end.uniq

      # Convert to OpenAPI tag objects
      tags.map do |tag|
        {
          name: tag,
          description: "Operations related to #{tag}"
        }
      end
    end

    # Extract paths from endpoints for OpenAPI schema
    #
    # @param endpoints [Array<Hash>] List of endpoints
    # @return [Hash] Paths object for OpenAPI schema
    def extract_paths(endpoints)
      paths = {}

      # Group endpoints by path
      endpoints.group_by { |e| e[:path] }.each do |path, path_endpoints|
        # Convert API path to OpenAPI path parameters format
        openapi_path = path.gsub(%r{/api/v\d+}, '')
                           .gsub(%r{/:([^/]+)}, '/{\1}')

        # Skip if path is empty
        next if openapi_path.blank?

        paths[openapi_path] = {}

        # Add each HTTP method
        path_endpoints.each do |endpoint|
          method = endpoint[:method].downcase

          # Skip if method is invalid
          next unless %w[get post put delete patch head options].include?(method)

          paths[openapi_path][method] = {
            tags: extract_endpoint_tags(endpoint),
            summary: endpoint[:description].split("\n").first || '',
            description: endpoint[:description],
            operationId: "#{method}#{openapi_path.gsub(/[{}\/]/, '_')}",
            parameters: extract_path_parameters(openapi_path) + extract_query_parameters(endpoint),
            responses: {
              '200' => {
                description: endpoint[:description].split("\n").first || 'Successful operation'
              }
            }
          }

          # Add request body for non-GET methods
          if %w[post put patch].include?(method) && endpoint[:params].present?
            paths[openapi_path][method][:requestBody] = extract_request_body(endpoint)
          end
        end
      end

      paths
    end

    # Extract tags for a specific endpoint
    #
    # @param endpoint [Hash] Endpoint details
    # @return [Array<String>] List of tags for the endpoint
    def extract_endpoint_tags(endpoint)
      path_segments = endpoint[:path].split('/')
      # Use the first meaningful segment (after /api/v4)
      [path_segments[3] || 'general']
    end

    # Extract path parameters from an OpenAPI path
    #
    # @param path [String] OpenAPI path
    # @return [Array<Hash>] List of path parameters
    def extract_path_parameters(path)
      # Extract {parameter} from path
      path.scan(/{([^}]+)}/).flatten.map do |param|
        {
          name: param,
          in: 'path',
          required: true,
          description: "The #{param} parameter",
          schema: {
            type: 'string'
          }
        }
      end
    end

    # Extract query parameters from an endpoint
    #
    # @param endpoint [Hash] Endpoint details
    # @return [Array<Hash>] List of query parameters
    def extract_query_parameters(endpoint)
      query_params = []

      return query_params unless endpoint[:params].is_a?(Hash)

      endpoint[:params].each do |name, details|
        # Convert name to string to ensure we can safely use it
        name = name.to_s if name.is_a?(Symbol)

        # Skip path parameters and non-query parameters
        next if endpoint[:path].include?(":#{name}")
        next if %w[route_info format].include?(name.to_s)

        # Ensure details is a hash
        details = {} unless details.is_a?(Hash)

        param = {
          name: name,
          in: 'query',
          required: details[:required] == true,
          schema: {}
        }

        # Add description if available
        param[:description] = details[:desc] if details[:desc].present?

        # Set parameter type
        param_type = details[:type].to_s
        case param_type
        when 'Integer'
          param[:schema][:type] = 'integer'
        when 'Boolean'
          param[:schema][:type] = 'boolean'
        when 'Array'
          param[:schema][:type] = 'array'
          param[:schema][:items] = { type: 'string' }
        else
          param[:schema][:type] = 'string'
        end

        query_params << param
      end

      query_params
    end

    # Extract request body from an endpoint
    #
    # @param endpoint [Hash] Endpoint details
    # @return [Hash] Request body for OpenAPI schema
    def extract_request_body(endpoint)
      properties = {}
      required = []

      return nil unless endpoint[:params].is_a?(Hash)

      endpoint[:params].each do |name, details|
        # Convert name to string to ensure we can safely use it
        name = name.to_s if name.is_a?(Symbol)

        # Skip path parameters
        next if endpoint[:path].include?(":#{name}")
        next if %w[route_info format].include?(name.to_s)

        # Ensure details is a hash
        details = {} unless details.is_a?(Hash)

        # Add to required list if needed
        required << name if details[:required] == true

        # Set property type
        prop = {}
        case details[:type]
        when 'Integer'
          prop[:type] = 'integer'
        when 'Boolean'
          prop[:type] = 'boolean'
        when 'Array'
          prop[:type] = 'array'
          prop[:items] = { type: 'string' }
        else
          prop[:type] = 'string'
        end

        # Add description if available
        prop[:description] = details[:desc] if details[:desc].present?

        properties[name] = prop
      end

      # Only add request body if there are properties
      return nil if properties.empty?

      {
        content: {
          'application/json': {
            schema: {
              type: 'object',
              properties: properties,
              required: required.empty? ? nil : required
            }
          }
        }
      }
    end

    # Extract detailed information about a specific endpoint
    #
    # @param route [Grape::Route] The Grape route object
    # @return [Hash] Endpoint details with method, path, and parameters
    def extract_endpoint_details(route)
      app_class = route.app.options[:for]
      path = normalize_path(route.origin)
      method = route.request_method
      params = extract_params(route)
      description = extract_description(route)
      feature_category = extract_feature_category(app_class, route)

      {
        method: method,
        path: path,
        params: params,
        description: description,
        feature_category: feature_category,
        endpoint_id: API::Base.endpoint_id_for_route(route)
      }
    end

    # Extract parameter information from a route
    #
    # @param route [Grape::Route] The Grape route object
    # @return [Hash] Parameters information
    def extract_params(route)
      params = route.params || {}

      # Remove some internal parameters
      params.except('route_info', 'format')
    end

    # Extract the description from a route
    #
    # @param route [Grape::Route] The Grape route object
    # @return [String] Route description or empty string
    def extract_description(route)
      if route.entity.is_a?(Hash)
        desc = route.entity&.dig(:desc)
        return desc.to_s if desc.present?
      end

      desc = route.options[:desc]
      return desc.to_s if desc.present?

      ""
    end

    # Extract feature category for an endpoint
    #
    # @param app_class [Class] The API class
    # @param route [Grape::Route] The Grape route object
    # @return [Symbol, nil] Feature category symbol or nil
    def extract_feature_category(app_class, route)
      path = API::Base.path_for_app(route.app)
      app_class.try(:feature_category_for_action, path)
    end

    # Normalize API path for better readability
    #
    # @param path [String] Original path
    # @return [String] Normalized path
    def normalize_path(path)
      # Remove format suffix
      path = path.sub('(.:format)', '')

      # Add leading slash if missing
      path = "/#{path}" unless path.start_with?('/')

      # Add API prefix if missing
      path = "/api#{path}" unless path.start_with?('/api')

      path
    end
  end
end
