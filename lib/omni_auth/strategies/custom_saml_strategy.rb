# frozen_string_literal: true

require 'omniauth-oauth2'

module OmniAuth
  module Strategies
    class CustomSamlStrategy < ::OmniAuth::Strategies::SAML
      extend ::Gitlab::Utils::Override

      option :name, 'saml'

      override :setup_phase
      def setup_phase
        binding.pry

        super
      end

      override :request_phase
      def request_phase
        binding.pry
        super
      end

      def callback_url
        binding.pry
        # Your custom callback URL logic here
        options[:redirect_uri] || (full_host + callback_path+"/abcd")
      end
    end
  end
end
