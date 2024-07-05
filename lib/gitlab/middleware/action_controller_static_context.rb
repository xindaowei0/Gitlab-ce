# frozen_string_literal: true

module Gitlab
  module Middleware
    class ActionControllerStaticContext
      def initialize(app)
        @app = app
      end

      def call(env)
        return @app.call(env) unless Feature.enabled?(:controller_static_context, Feature.current_request)

        req = ActionDispatch::Request.new(env)

        action_name = req.path_parameters[:action]
        Gitlab::ApplicationContext.push(
          caller_id: req.controller_class.endpoint_id_for_action(action_name),
          feature_category: req.controller_class.feature_category_for_action(action_name).to_s
        )

        @app.call(env)
      end
    end
  end
end
