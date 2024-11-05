# frozen_string_literal: true

module Ci
  module JobToken
    module Jwt
      class Encode < Gitlab::Authz::Token::Encode
        extend ::Ci::JobToken::Jwt::Token

        LEEWAY = 5.minutes

        def initialize(job)
          @job = job

          super
        end

        def jwt
          return unless job.running?

          encode(expire_time: expire_time)
        end

        private

        attr_reader :job

        def expire_time
          timeout = [JSONWebToken::Token::DEFAULT_EXPIRE_TIME, job.metadata_timeout.to_i].max
          Time.current + timeout + LEEWAY
        end
      end
    end
  end
end
