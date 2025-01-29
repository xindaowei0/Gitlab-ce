# frozen_string_literal: true

module Integrations
  module Base
    module Mattermost
      extend ActiveSupport::Concern

      class_methods do
        def title
          _('Mattermost notifications')
        end

        def description
          s_('Send notifications about project events to Mattermost channels.')
        end

        def to_param
          'mattermost'
        end

        def help
          build_help_page_url(
            'user/project/integrations/mattermost.md',
            s_("Send notifications about project events to Mattermost channels.")
          )
        end

        def webhook_help
          'http://mattermost.example.com/hooks/...'
        end
      end

      included do
        include Base::ChatNotification
        include SlackMattermostNotifier
        include SlackMattermostFields
        include HasAvatar

        def default_channel_placeholder
          'my-channel'
        end

        override :configurable_channels?
        def configurable_channels?
          true
        end
      end
    end
  end
end
