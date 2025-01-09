# frozen_string_literal: true

module Net
  class HTTPResponse
    module FinishOverride
      # rubocop:disable Gitlab/ModuleWithInstanceVariables -- This is a Monkey Patch
      def finish
        Gitlab::AppJsonLogger.debug(message: 'net/http: response decompressed', size: @inflate.total_out)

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
