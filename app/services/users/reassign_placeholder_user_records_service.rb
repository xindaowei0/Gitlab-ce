# frozen_string_literal: true

module Users
  class ReassignPlaceholderUserRecordsService
    NoReassignToUser = Class.new(StandardError)

    attr_accessor :import_source_user

    def initialize(import_source_user)
      @import_source_user = import_source_user
    end

    def execute
      return unless import_source_user.reassignment_in_progress?

      Import::SourceUserPlaceholderReference.model_groups_for_source_user(import_source_user).each do |reference_group|
        user_reference_column = reference_group.user_reference_column

        Import::SourceUserPlaceholderReference.model_relations_for_source_user_reference(
          model: reference_group.model,
          source_user: import_source_user,
          user_reference_column: user_reference_column
        ) do |model_relation, placeholder_references|
          model_relation.update_all({ user_reference_column => import_source_user.reassign_to_user_id })
          placeholder_references.delete_all
        end
      end

      import_source_user.complete!
    end
  end
end
