module GrapeOpenapiGenerator
  class Builder
    attr_reader :routes_data, :config

    def initialize(routes_data)
      @routes_data = routes_data
      @config = GrapeOpenapiGenerator.configuration
    end

    def build
      {
        openapi: '3.1.0',
        info: build_info,
        servers: config.servers,
        paths: build_paths,
        components: build_components,
        tags: build_tags,
        security: build_global_security
      }.compact
    end

    private

    def build_info
      info = {
        title: config.title,
        version: config.version,
        description: config.description
      }

      info[:termsOfService] = config.terms_of_service if config.terms_of_service
      info[:contact] = config.contact if config.contact.present?
      info[:license] = config.license if config.license.present?

      info
    end

    def build_paths
      paths = {}

      @routes_data.each do |route|
        path = route[:path]
        method = route[:method]

        paths[path] ||= {}
        paths[path][method] = build_operation(route)
      end

      paths
    end

    def build_operation(route)
      operation = {
        summary: route[:summary],
        description: route[:description],
        operationId: route[:operation_id],
        tags: route[:tags]
      }

      operation[:parameters] = route[:parameters] if route[:parameters].present?
      operation[:requestBody] = route[:request_body] if route[:request_body]
      operation[:responses] = route[:responses] if route[:responses].present?
      operation[:security] = route[:security] if route[:security]

      operation.compact
    end

    def build_components
      components = {}

      # Add security schemes if configured
      if config.security_schemes.present?
        components[:securitySchemes] = config.security_schemes
      end

      # Add reusable schemas - currently these are all built inline
      components[:schemas] = build_schemas

      # Add reusable parameters - not sure if we need these
      components[:parameters] = build_reusable_parameters

      components.presence
    end

    def build_schemas
      schemas = {}

      # Example: Add common error schema
      schemas[:Error] = {
        type: 'object',
        properties: {
          error: { type: 'string' },
          message: { type: 'string' },
          status: { type: 'integer' }
        }
      }

      # This should be expanded to deal with reusable schemas, rather than the inline strategy used currently

      schemas
    end

    def build_reusable_parameters
      # Common parameters that can be referenced
      # Probably not sensible to use this method, since they aren't universal parameters
      {
        page: {
          name: 'page',
          in: 'query',
          description: 'Page number for pagination',
          schema: { type: 'integer', minimum: 1, default: 1 }
        },
        per_page: {
          name: 'per_page',
          in: 'query',
          description: 'Number of items per page',
          schema: { type: 'integer', minimum: 1, maximum: 100, default: 20 }
        }
      }
    end

    def build_tags
      all_tags = @routes_data.flat_map { |route| route[:tags] }.uniq

      all_tags.map do |tag|
        {
          name: tag,
          description: config.tag_name_transformer.call(tag)
        }
      end
    end

    def build_global_security
      return nil unless config.security_schemes.present?

      # Default global security (can be overridden per operation)
      config.security_schemes.keys.map { |scheme| { scheme => [] } }
    end
  end
end
