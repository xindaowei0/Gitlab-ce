# frozen_string_literal: true

module Net
  class HTTPResponse
    module FinishOverride
      # rubocop:disable Gitlab/ModuleWithInstanceVariables -- This is a Monkey Patch
      def finish
        if Gitlab.config.gitlab.log_decompressed_response_bytesize > 0 &&
            @inflate.total_out > Gitlab.config.gitlab.log_decompressed_response_bytesize
          Gitlab::AppJsonLogger.debug(message: 'net/http: response decompressed',
            decompressed_response_size: @inflate.total_out,
            decompressed_response_limit: Gitlab.config.gitlab.log_decompressed_response_bytesize)
        end

        super
      end
      # rubocop:enable Gitlab/ModuleWithInstanceVariables
    end

    # Limit the maximum decompression size
    class Inflater
      prepend FinishOverride
    end
  end
end
