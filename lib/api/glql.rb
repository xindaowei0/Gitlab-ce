# frozen_string_literal: true

require 'gitlab_query_language'
require 'yaml'

module API
  class Glql < ::API::Base
    include ::API::Concerns::AiWorkflowsAccess
    include APIGuard

    feature_category :integrations
    urgency :low

    allow_ai_workflows_access

    MAXIMUM_QUERY_LIMIT = 100

    resource :glql do
      desc 'Execute GLQL query' do
        detail 'Execute a GLQL (GitLab Query Language) query'
        success code: 200
        failure [
          { code: 400, message: 'Bad request' },
          { code: 401, message: 'Unauthorized' },
          { code: 403, message: 'Forbidden' },
          { code: 429, message: 'Too Many Requests' },
          { code: 500, message: 'Internal server error' }
        ]
        tags %w[glql]
      end
      params do
        requires :glql_yaml, type: String, desc: 'The full GLQL code block containing YAML configuration and query',
          values: ->(v) { v.bytesize <= 10_000 } # 10KB limit
      end
      post do
        # Parse the GLQL code block to extract query and configuration
        parser_service = ::Integrations::Glql::ParserService.new(glql_yaml: params[:glql_yaml])
        parsed_glql = parser_service.execute
        query = parsed_glql[:query]
        config = parsed_glql[:config]

        # Extract configuration values with defaults
        fields = config['fields'] || 'title'
        limit = get_limit(config['limit'])
        sort = config['sort']
        group = config['group']
        project = config['project']

        # Compile the GLQL into GraphQL
        compile_context = get_compile_context(
          user: current_user,
          fields: fields,
          sort: sort,
          project: project,
          group: group
        )
        compiled_glql = ::Glql.compile(query, compile_context)

        bad_request!(compiled_glql['output']) unless compiled_glql['success']

        # Use GLQL service to execute GraphQL with proper rate limiting and logging
        query_service = ::Integrations::Glql::QueryService.new(
          current_user: current_user,
          original_query: params[:glql_yaml],
          request: request,
          current_organization: Gitlab::ApplicationContext.current_context_attribute('organization').presence
        )

        variables = get_variables(compiled_glql['variables'])
        variables['limit'] = limit if limit

        glql_result = query_service.execute(
          query: compiled_glql['output'],
          variables: variables
        )

        # Log GLQL-specific execution details for Duo optimization
        # Note: QueryService already logged basic execution metrics (timeouts, complexity, slow queries)
        # This adds GLQL-specific context (original query, generated GraphQL, fields, context)
        query_sha = Digest::SHA256.hexdigest(params[:glql_yaml])
        ::Integrations::Glql::LoggingService.new(
          current_user: current_user,
          result: glql_result,
          query_sha: query_sha,
          glql_query: params[:glql_yaml],
          generated_graphql: compiled_glql['output'],
          fields: fields,
          context: compile_context
        ).execute

        # Handle rate limiting
        error!(glql_result[:errors].first[:message], 429) if glql_result[:rate_limited]

        # Transform the GraphQL output into a format that GLQL understands
        transform_context = { fields: fields }
        transform_context[:username] = current_user.username if current_user.present?

        transformed_graphql = ::Glql.transform(glql_result[:data], transform_context)

        bad_request!(transformed_graphql['error']) unless transformed_graphql['success']

        status 200
        transformed_graphql
      end
    end

    helpers do
      def get_compile_context(fields:, user: nil, sort: nil, project: nil, group: nil)
        context = {
          fields: fields,
          featureFlags: {
            glqlWorkItems: Feature.enabled?(:glql_work_items, user)
          }
        }

        context[:username] = user.username if user.present?
        context[:sort] = sort if sort
        context[:project] = project if project
        context[:group] = group if group && !project

        context
      end

      # Ensure limit is a valid int and doesn't exceed maximum, default to the maximum
      def get_limit(param_limit)
        return MAXIMUM_QUERY_LIMIT unless param_limit.present?

        limit = param_limit.to_i

        return MAXIMUM_QUERY_LIMIT if limit <= 0 || limit > MAXIMUM_QUERY_LIMIT

        limit
      end

      def get_variables(glql_variables)
        return {} if glql_variables.nil? || glql_variables.empty?

        glql_variables.transform_values { |variable_data| variable_data["value"] }
      end
    end
  end
end
