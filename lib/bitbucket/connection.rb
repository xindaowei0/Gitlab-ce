# frozen_string_literal: true

module Bitbucket
  class Connection
    DEFAULT_API_VERSION = '2.0'
    DEFAULT_BASE_URI    = 'https://api.bitbucket.org/'
    DEFAULT_QUERY       = {}.freeze

    attr_reader :options

    delegate :get, to: :connection

    def initialize(options = {})
      @options = options
    end

    def connection
      @connection ||= if oauth_connection?
                        Bitbucket::OauthConnection.new(options)
                      else
                        Bitbucket::AppPasswordConnection.new(options)
                      end
    end

    private

    def oauth_connection?
      options.key?(:refresh_token)
    end
  end
end
