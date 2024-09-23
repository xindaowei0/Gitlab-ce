# frozen_string_literal: true

# Vite Ruby injects middleware that proxies requests with the `/vite-dev` prefix to the Vite development server.
# In unit and integration tests, there is no Rails server to proxy requests so we need to make the request directly
# to the Vite server.
# Based on https://github.com/fphilipe/premailer-rails/blob/33287e89f7a330e1a2c55d15a59ab8ebab72d92f/lib/premailer/rails/css_loaders/network_loader.rb
module Gitlab
  module Premailer
    module ViteLoader
      extend self

      include ViteHelper

      def load(url)
        return unless vite_enabled?

        uri = ::Premailer::Rails::CSSLoaders::NetworkLoader.uri_for_url(url)

        return unless uri

        uri.host = ViteRuby.config.host
        uri.port = ViteRuby.config.port

        Net::HTTP.get(uri, { 'Accept' => 'text/css' })
      end
    end
  end
end
