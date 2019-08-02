# frozen_string_literal: true

module Gitlab
  module ContentSecurityPolicy
    class ConfigLoader
      DIRECTIVES = %w(base_uri child_src connect_src default_src font_src
                      form_action frame_ancestors frame_src img_src manifest_src
                      media_src object_src script_src style_src worker_src).freeze

      def load(policy)
        DIRECTIVES.each do |directive|
          arguments = arguments_for(directive)

          next unless arguments.present?

          policy.public_send(directive, *arguments) # rubocop:disable GitlabSecurity/PublicSend
        end
      end

      def arguments_for(directive)
        arguments = Settings.gitlab.content_security_policy.directives[directive.to_s]

        return unless arguments.present?

        arguments.split(' ')
      end
    end
  end
end
