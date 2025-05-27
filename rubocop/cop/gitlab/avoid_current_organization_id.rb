# frozen_string_literal: true

module RuboCop
  module Cop
    module Gitlab
      # Discourages the use of `Current.organization&.id`.
      #
      # This pattern can hide issues where `Current.organization` might be unexpectedly nil.
      # It's often better to explicitly check for `Current.organization`'s presence
      # or ensure it's loaded, rather than relying on safe navigation for the ID.
      #
      # @example
      #
      #   # bad
      #   id = Current.organization&.id
      #   id = ::Current.organization&.id
      #
      #   # good
      #   # Option 1: Ensure Current.organization is loaded or handle nil
      #   organization = Current.organization
      #   if organization
      #     id = organization.id
      #   else
      #     # Handle missing organization
      #   end
      #
      #   # Option 2: If Current.organization is expected to be present (this is most likely the case)
      #   id = Current.organization.id # This will raise NoMethodError if nil, making issues visible
      #
      class AvoidCurrentOrganizationId < RuboCop::Cop::Base
        MSG = 'Avoid using `Current.organization&.id`. Consider alternative ways to access the organization ID or handle nil explicitly.'

        # Defines a node matcher for the pattern `Current.organization&.id` or `::Current.organization&.id`.
        # (csend          # Matches a safe navigation call (`&.`)
        #   (send          # The receiver of the safe navigation call
        #     (const       # The receiver of the `organization` call, which is a constant
        #       {nil? | cbase} # Matches either a namespaced constant (nil? for no namespace) or a top-level constant (cbase for `::`)
        #       :Current)    # The constant name is `Current`
        #     :organization) # The method called on `Current` is `organization`
        #   :id)            # The method called via safe navigation is `id`
        def_node_matcher :current_organization_safe_id?, <<~PATTERN
          (csend
            (send
              (const {nil? | cbase} :Current) :organization) :id)
        PATTERN

        # Called when a safe navigation method call (csend) node is encountered.
        def on_csend(node)
          # Check if the node matches the `current_organization_safe_id?` pattern.
          return unless current_organization_safe_id?(node)

          # If it matches, add an offense for this node.
          add_offense(node)
        end
      end
    end
  end
end
