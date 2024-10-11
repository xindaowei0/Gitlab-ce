# frozen_string_literal: true

module Gitlab
  module LegacyGithubImport
    class BaseFormatter
      attr_reader :client, :formatter, :project, :raw_data, :source_user_mapper

      def initialize(project, raw_data, client = nil, source_user_mapper = nil)
        @project = project
        @raw_data = raw_data
        @client = client
        @formatter = Gitlab::ImportFormatter.new
        @source_user_mapper = source_user_mapper
      end

      def create!
        record = create_record
        push_placeholder_references(record, original_references) if source_user_mapper

        record
      end

      # rubocop: disable CodeReuse/ActiveRecord -- Existing legacy code
      def create_record
        association = project.public_send(project_association) # rubocop:disable GitlabSecurity/PublicSend

        association.find_or_create_by!(find_condition) do |record|
          record.attributes = attributes
        end
      end
      # rubocop: enable CodeReuse/ActiveRecord

      def push_placeholder_references(record, user_references)
        return unless Feature.enabled?(:importer_user_mapping,
          project) && Feature.enabled?(:gitea_user_mapping, project)

        user_references.each do |user_attribute, source_user_identifier|
          source_user = source_user_mapper.find_source_user(source_user_identifier)

          # Raise error in dev if source user does not exist
          unless source_user
            Gitlab::ErrorTracking.track_and_raise_for_dev_exception(StandardError.new('Invalid source user'))
            next
          end

          # Do not create a reference if the record is already associated with a real user
          next if source_user.accepted_status? && record[user_attribute] == source_user.reassign_to_user_id

          ::Import::PlaceholderReferences::PushService.from_record(
            import_source: imported_from,
            import_uid: project.import_state.id,
            record: record,
            source_user: source_user,
            user_reference_column: user_attribute
          ).execute
        end
      end

      def url
        raw_data[:url] || ''
      end

      def imported_from
        return ::Import::SOURCE_GITEA if project.gitea_import?
        return ::Import::SOURCE_GITHUB if project.github_import?

        ::Import::SOURCE_NONE
      end
    end
  end
end
