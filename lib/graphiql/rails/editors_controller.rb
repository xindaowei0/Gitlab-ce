module GraphiQL
  module Rails
    class EditorsController < ApplicationController
      def show
        render layout: 'only_peek_bar'
      end

      helper_method :graphql_endpoint_path
      def graphql_endpoint_path
        params[:graphql_path] || raise(%|You must include `graphql_path: "/my/endpoint"` when mounting GraphiQL::Rails::Engine|)
      end
    end
  end
end
