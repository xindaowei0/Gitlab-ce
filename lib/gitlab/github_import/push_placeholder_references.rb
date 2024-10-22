# frozen_string_literal: true

module Gitlab
  module GithubImport
    module PushPlaceholderReferences
      # Contains methods to push placeholder references for user contribution mapping

      # Pushes a placeholder reference using .from_record
      # Used when the record is available and the reference only requires a numeric key
      def push_with_record(record, attribute, source_user_identifier, user_mapper)
        return unless record.persisted?

        source_user = user_mapper.find_source_user(source_user_identifier)

        return if invalid_source_user?(record, attribute, source_user)

        ::Import::PlaceholderReferences::PushService.from_record(
          import_source: ::Import::SOURCE_GITHUB,
          import_uid: project.import_state.id,
          record: record,
          source_user: source_user,
          user_reference_column: attribute.to_sym
        ).execute
      end

      # Pushes placeholder references for each Note record found via an id look-up using .new
      # This is used as Note records are created using legacy_bulk_insert which
      # can return the ids of records created, but not the records themselves
      def push_note_refs_with_ids(ids, user_mapper)
        ids.each do |id|
          source_user = user_mapper.find_source_user(note[:author].id)

          gitlab_record = Note.find(id)

          next unless gitlab_record.persisted?
          next if invalid_source_user?(gitlab_record, :author_id, source_user)

          ::Import::PlaceholderReferences::PushService.new(
            import_source: ::Import::SOURCE_GITHUB.to_s,
            import_uid: project.import_state.id,
            source_user_id: source_user.id,
            source_user_namespace_id: source_user.namespace_id,
            model: gitlab_record.class,
            user_reference_column: :author_id,
            numeric_key: id).execute
        end
      end

      # Pushes a placeholder reference using a composite key.
      # This is used when the record requires a composite key for the reference.
      def push_with_composite_key(record, attribute, composite_key, source_user_identifier, user_mapper)
        return unless record.persisted?

        source_user = user_mapper.find_source_user(source_user_identifier)
        return if invalid_source_user?(record, attribute, source_user)

        ::Import::PlaceholderReferences::PushService.new(
          import_source: ::Import::SOURCE_GITHUB.to_s,
          import_uid: project.import_state.id,
          source_user_id: source_user.id,
          source_user_namespace_id: source_user.namespace_id,
          model: record.class,
          user_reference_column: attribute,
          composite_key: composite_key
        ).execute
      end

      # Do not create a reference if the object is nil or already associated
      # with a real user.
      def invalid_source_user?(record, attribute, source_user)
        source_user.nil? || (source_user.accepted_status? && record[attribute] == source_user.reassign_to_user_id)
      end
    end
  end
end
