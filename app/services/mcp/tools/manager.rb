# frozen_string_literal: true

module Mcp
  module Tools
    class Manager
      CUSTOM_TOOLS = {
        'get_mcp_server_version' => ::Mcp::Tools::GetServerVersionService.new(name: 'get_mcp_server_version')
      }.freeze

      attr_reader :tools

      def initialize
        @tools = build_tools
      end

      private

      def build_tools
        api_tools = {}
        aggregated_api_tools = {}

        ::API::API.routes.each do |route|
          settings = route.app.route_setting(:mcp)
          next if settings.blank?

          tool = Mcp::Tools::ApiTool.new(route)
          api_tools[settings[:tool_name].to_s] = tool

          aggregators = settings[:aggregators]
          next if aggregators.blank?

          aggregators.each do |aggregator|
            aggregated_api_tools[aggregator] ||= []
            aggregated_api_tools[aggregator] << tool
          end
        end

        aggregated_tools = aggregated_api_tools.to_h do |klass, tools|
          [klass.tool_name, klass.new(tools)]
        end

        { **api_tools, **CUSTOM_TOOLS, **aggregated_tools }
      end
    end
  end
end
