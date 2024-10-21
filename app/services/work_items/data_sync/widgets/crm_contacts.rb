# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class CrmContacts < Base
        def after_save_commit
          return unless target_work_item.get_widget(:crm_contacts)
          return unless work_item.namespace.root_ancestor == target_work_item.namespace.root_ancestor

          target_work_item.customer_relations_contacts = work_item.customer_relations_contacts
        end
      end
    end
  end
end
