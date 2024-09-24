# frozen_string_literal: true

module Gitlab
  module LegacyGithubImport
    class BaseFormatter
      attr_reader :client, :formatter, :project, :raw_data

      def initialize(project, raw_data, client = nil)
        @project = project
        @raw_data = raw_data
        @client = client
        @formatter = Gitlab::ImportFormatter.new
      end

      def create!
        record = create_record
        push_placeholder_references(record)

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

      def push_placeholder_references(record)
        return unless Feature.enabled?(:gitea_user_mapping, project)

        user_references = record.attributes.keys & ImportExport::Base::RelationFactory::USER_REFERENCES

        user_references.each do |user_reference|
          placeholder_user_id = record[user_reference]

          next unless placeholder_user_id

          # source_user = Import::SourceUserMapper.new(
          #   namespace: project.root_ancestor,
          #   source_hostname: client.host,
          #   import_type: imported_from
          # ).find_source_user(source_user_identifier)

          # TODO: This does not take advantage of caching, i.e. this is N+1
          source_user = ::Import::SourceUser.find_source_user(
            placeholder_user_id: placeholder_user_id,
            namespace: project.root_ancestor,
            source_hostname: client.host,
            import_type: imported_from
          )

          next if source_user.nil? || source_user.accepted_status?

          ::Import::PlaceholderReferences::PushService.from_record(
            import_source: imported_from,
            import_uid: project.import_state.id,
            record: record,
            source_user: source_user,
            user_reference_column: user_reference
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
