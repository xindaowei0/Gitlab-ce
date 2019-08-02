# frozen_string_literal: true

module Haml
  module Filters
    module SecureJavascript
      include Base

      def render_with_options(*args)
        javascript = Javascript.render_with_options(*args)

        javascript.tap do
          javascript.sub!(/\A<script([^>]*)>/, "<script\\1 nonce='#{nonce}'>") if nonce
        end
      end

      def nonce
        Gitlab::Middleware::ContentSecurityPolicyNonce.nonce
      end
    end
  end
end
