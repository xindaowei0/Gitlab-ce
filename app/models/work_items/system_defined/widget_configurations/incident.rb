module WorkItems
  module SystemDefined
    # Didn't move it to the correct location. Just for illustration purposes.
    # module TypeConfigurations
    module WidgetConfigurations
      module Incident
        # This is what we want to use for generating the type configuration
        #
        # This is an evolution of the original proposal of using these modules to seed the
        # widget configurations for system-defined types.
        #
        # Instead we want to use the `.configuration` method to return the hash
        # that populates system defined types using the FixedItemsModel.
        #
        # I didn't change that for these modules because Stefanos
        # is already working on building the actual implementation.
        def configuration
          {
            id: 10,
            name: 'Incident',
            widgets: WIDGETS,
            widget_options: WIDGET_OPTIONS,
            use_legacy_view: true,
            required_widgets: %i[title description timeline],
            group_level: false,
            project_level: true
          }
        end

        WIDGETS = %i[
          assignees
          award_emoji
          crm_contacts
          current_user_todos
          custom_fields
          description
          development
          email_participants
          hierarchy
          iteration
          labels
          linked_items
          linked_resources
          milestone
          notes
          notifications
          participants
          time_tracking
        ].freeze

        WIDGET_OPTIONS = {}.freeze
      end
    end
  end
end
