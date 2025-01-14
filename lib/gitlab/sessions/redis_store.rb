# frozen_string_literal: true

module Gitlab
  module Sessions
    class RedisStore < ActionDispatch::Session::RedisStore
      DELIMITER = '-'

      attr_reader :session_cookie_token_prefix

      def initialize(app, options = {})
        super

        cell_id = Gitlab.config.cell.id
        @session_cookie_token_prefix = if options.fetch(:session_cookie_token_prefix, '').present?
                                         options[:session_cookie_token_prefix]
                                       elsif cell_id.present?
                                         "cell-#{cell_id}"
                                       else
                                         ""
                                       end
      end

      def generate_sid
        delimiter = session_cookie_token_prefix.empty? ? '' : DELIMITER
        Rack::Session::SessionId.new(session_cookie_token_prefix + delimiter + super.public_id)
      end
    end
  end
end
