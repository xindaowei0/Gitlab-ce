# frozen_string_literal: true

module Import
  class ReassignPlaceholderUserRecordsService
    NoReassignToUser = Class.new(StandardError)

    GROUP_FINDER_MEMBER_RELATIONS = %i[direct inherited shared_from_groups].freeze
    PROJECT_FINDER_MEMBER_RELATIONS = %i[direct inherited invited_groups shared_into_ancestors].freeze

    def initialize(import_source_user, current_user:)
      @import_source_user = import_source_user
      @current_user = current_user
      @real_user_id = import_source_user.reassign_to_user_id
    end

    def execute
      return unless import_source_user.reassignment_in_progress?

      reassign_placeholder_references
      create_group_memberships
      create_project_memberships

      import_source_user.complete!
    end

    private

    attr_accessor :current_user, :import_source_user, :real_user_id

    def reassign_placeholder_references
      Import::SourceUserPlaceholderReference.model_groups_for_source_user(import_source_user).each do |reference_group|
        model = reference_group.model
        user_reference_column = reference_group.user_reference_column

        begin
          Import::SourceUserPlaceholderReference.model_relations_for_source_user_reference(
            model: model,
            source_user: import_source_user,
            user_reference_column: user_reference_column
          ) do |model_relation, placeholder_references|
            reassign_placeholder_records_batch(model_relation, placeholder_references, user_reference_column)
          end
        rescue NameError => e
          ::Import::Framework::Logger.error(
            message: "#{model} is not a model, #{user_reference_column} cannot be reassigned.",
            error: e.message,
            source_user_id: import_source_user&.id
          )

          next
        end
      end
    end

    def reassign_placeholder_records_batch(model_relation, placeholder_references, user_reference_column)
      ApplicationRecord.transaction do
        model_relation.update_all({ user_reference_column => real_user_id })
        placeholder_references.delete_all
      end
    rescue ActiveRecord::RecordNotUnique
      placeholder_references.each do |placeholder_reference|
        reassign_placeholder_record(placeholder_reference, user_reference_column)
      end
    end

    def reassign_placeholder_record(placeholder_reference, user_reference_column)
      placeholder_reference.model_record.update!({ user_reference_column => real_user_id })
      placeholder_reference.destroy!
    rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
      log_warn('Unable to reassign record, reassigned user is invalid or not unique')
    end

    # rubocop:disable CodeReuse/ActiveRecord -- temporarily while I explore code
    def create_group_memberships
      # Could somehow order these based on their hierarchy.
      # Gitlab::ObjectHierarchy
      #   .new(::Group.where(id: group.id))
      #   .base_and_descendants(with_depth: true)
      #   .order_by(:depth)
      # Otherwise we could expect data to be written in order of root -> leaf and order by created_at.

      # Select only groups that are still in the namespace of the source user.
      Import::Placeholders::Membership.includes(:group).order(:created_at)
        .by_source_user(import_source_user)
        .by_groups_in_namespace(import_source_user.namespace)
        .find_each do |placeholder_membership|
          create_membership(placeholder_membership.group, placeholder_membership)
        end

      # Delete all group records
      Import::Placeholders::Membership.by_source_user(import_source_user).by_any_group.delete_all
    end

    def create_project_memberships
      Import::Placeholders::Membership.includes(:project)
        .by_source_user(import_source_user)
        .by_projects_in_namespace(import_source_user.namespace)
        .find_each do |reference|
          create_membership(reference.project, reference)
        end

      Import::Placeholders::Membership.by_source_user(import_source_user).by_any_project.delete_all
    end
    # rubocop:enable CodeReuse/ActiveRecord

    def create_membership(memberable, reference)
      existing_membership = find_existing_membership(memberable)

      # If user is already a member with higher existing (inherited) membership
      # skip creating a new membership.
      if existing_membership && (existing_membership.access_level >= reference.access_level)
        log_info('Existing membership of same or higher access level found for user found, skipping',
          reference: reference.attributes,
          existing_membership: existing_membership.attributes.slice(
            'id', 'access_level', 'source_id', 'source_type', 'user_id'
          )
        )

        return
      end

      membership = memberable.members.new({
        user_id: real_user_id,
        access_level: reference.access_level,
        expires_at: reference.expires_at,
        created_by_id: current_user.id,
        importing: true
      })

      # TODO what exceptions can be thrown here?
      memberable.class.transaction do
        # If an existing direct user membership had lower access level,
        # destroy this membership and allow the creation of a new one with the higher level.
        existing_membership.destroy if existing_membership && existing_membership.source == memberable

        membership.save
      end

      return if membership.persisted?

      log_error('Unable to create membership',
        error: membership.errors.full_messages.to_sentence,
        reference: reference.attributes
      )
    end

    def find_existing_membership(memberable)
      if memberable.is_a?(Project)
        existing_project_membership(memberable)
      else
        existing_group_membership(memberable)
      end
    end

    def existing_project_membership(project)
      MembersFinder.new(project, current_user)
        .execute(include_relations: PROJECT_FINDER_MEMBER_RELATIONS)
        .find_by_user_id(real_user_id)
    end

    def existing_group_membership(group)
      GroupMembersFinder.new(group, current_user)
        .execute(include_relations: GROUP_FINDER_MEMBER_RELATIONS)
        .find_by_user_id(real_user_id)
    end

    def logger
      Framework::Logger
    end

    def log_info(...)
      logger.info(logger_params(...))
    end

    def log_warn(...)
      logger.warn(logger_params(...))
    end

    def log_error(...)
      logger.error(logger_params(...))
    end

    def logger_params(message:, **params)
      params.merge(
        message: message,
        source_user_id: import_source_user.id
      )
    end
  end
end
