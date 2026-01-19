# frozen_string_literal: true

namespace :gitlab do
  namespace :js do
    desc "Make a js file with all rails route URL helpers"
    task routes: :environment do
      require 'gitlab/js_routes'

      original_route_source_locations = ActionDispatch::Routing::Mapper.route_source_locations

      begin
        # Enable route source_location so we can determine how to split up the
        # JavaScript path helpers into multiple files.
        ActionDispatch::Routing::Mapper.route_source_locations = true

        # Reload routes to capture source locations
        Rails.application.reload_routes!
        Gitlab::JsRoutes.generate!
      ensure
        # Restore original setting
        ActionDispatch::Routing::Mapper.route_source_locations = original_route_source_locations
      end
    end
  end
end
