# frozen_string_literal: true

module Gitlab
  module GrapeOpenapi
    class Configuration
      attr_accessor :api_prefix, :api_version, :servers, :security_schemes

      def initialize
        @api_prefix = "api"
        @api_version = "v1"
        @servers = []
        @security_schemes = []
      end
    end
  end
end
