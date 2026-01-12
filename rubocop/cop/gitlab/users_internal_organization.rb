# frozen_string_literal: true

module RuboCop
  module Cop
    module Gitlab
      # Prevents direct calls to Users::Internal bot methods without organization context.
      #
      # @example
      #
      #   # bad
      #   Users::Internal.alert_bot
      #   Users::Internal.support_bot
      #
      #   # good
      #   Users::Internal.in_organization(organization).alert_bot
      #   Users::Internal.in_organization(organization).support_bot
      #
      class UsersInternalOrganization < RuboCop::Cop::Base
        MSG = 'Use `Users::Internal.in_organization(organization).%s` instead of calling `Users::Internal.%s` directly.'

        RESTRICTED_METHODS = %i[
          alert_bot
          security_bot
          support_bot
          automation_bot
          duo_code_review_bot
          admin_bot
          ghost
        ].freeze

        # @!method users_internal_direct_call?(node)
        def_node_matcher :users_internal_direct_call?, <<~PATTERN
          (send
            (const
              (const {nil? cbase} :Users) :Internal)
            {#{RESTRICTED_METHODS.map(&:inspect).join(' ')}}
          )
        PATTERN

        def on_send(node)
          return unless users_internal_direct_call?(node)

          method_name = node.method_name
          add_offense(node, message: format(MSG, method_name, method_name))
        end
        alias_method :on_csend, :on_send
      end
    end
  end
end
