# frozen_string_literal: true

module RuboCop
  module Cop
    module Gitlab
      # Cop that checks for correct naming of permissions
      class PermissionName < RuboCop::Cop::Base
        MSG = 'Permission names should follow the pattern: verb-feature(-subfeature) using approved verbs'

        APPROVED_VERBS = %w[
          create
          read
          update
          delete
          push
          download
        ].freeze

        def_node_matcher :enable_call?, <<~PATTERN
          (send nil? :enable $...)
        PATTERN

        def_node_matcher :prevent_call?, <<~PATTERN
          (send nil? :prevent $...)
        PATTERN

        def on_send(node)
          abilities = []
          abilities.concat(enable_call?(node) || [])
          abilities.concat(prevent_call?(node) || [])

          abilities.flatten.each do |ability|
            next unless ability.sym_type?

            ability_name = ability.value.to_s
            next if ability_name.empty?

            add_offense(ability) unless valid_ability_name?(ability_name)
          end
        end

        private

        def valid_ability_name?(ability_name)
          parts = ability_name.split('_')
          verb = parts.first
          APPROVED_VERBS.include?(verb)
        end
      end
    end
  end
end
