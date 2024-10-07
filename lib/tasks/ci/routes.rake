# frozen_string_literal: true

namespace :ci do
  namespace :routes do
    desc "GitLab | CI | List routes available to CI_JOB_TOKEN"
    task job_token: :environment do
      puts "| Permission | Method | Path | Description |"
      puts "| ---------- | ------ | ---- | ----------- |"
      API::API
        .routes
        .find_all { |r| r.version == "v4" && r.settings.dig(:authentication, :job_token_allowed) }
        .each { |route| puts formatted_route(route) }
    end

    def description_for(route)
      route.options[:settings][:description][:description] if route.options[:settings][:description]
    end

    def permission_for(route)
      route.settings.dig(:authorization, :permission)
    end

    def formatted_route(route)
      "| #{permission_for(route)} | #{route.options[:method]} | #{route.path} | #{description_for(route)} |"
    end
  end
end
