# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

module Gitlab
  module BackgroundMigration
    class UpdateMissingImageNamesInContainerScanningFindings < BatchedMigrationJob
      operation_name :update_missing_image_names_in_container_scanning_findings
      feature_category :vulnerability_management

      # report_type = 2 == container scanning
      scope_to ->(relation) do
        relation.where(report_type: 2)
               .where('vulnerability_occurrences.name LIKE ?', 'CVE-% in :%')
               .joins(
                 'INNER JOIN vulnerability_identifiers ON ' \
                   'vulnerability_occurrences.primary_identifier_id = vulnerability_identifiers.id')
               .select(
                 "vulnerability_occurrences.*, " \
                   "encode(vulnerability_occurrences.location_fingerprint, 'hex') as decoded_location_fingerprint, " \
                   "encode(vulnerability_identifiers.fingerprint, 'hex') as primary_identifier_fingerprint")
      end

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.each do |record|
            update_vulnerability_occurrence(record)
          end
        end
      end

      private

      def update_vulnerability_occurrence(record)
        image_name = record.location['image']

        return unless image_name.present? && record.name.present? && record.location_fingerprint.present?

        old_name = record.name

        # Replace 'CVE-1234-1234 in :package' with 'CVE-1234-1234 in image:package'
        new_name = old_name.sub(/CVE-(.*?) in :(.*)/, "CVE-\\1 in #{image_name}:\\2")

        return if old_name == new_name

        # This may be a problem since docker_image_name_without_tag in
        # ee/lib/gitlab/ci/reports/security/locations/container_scanning.rb may use a default_branch_image
        # rather than the actual image... But we can't access that in the record
        new_fingerprint = Digest::SHA256.hexdigest(new_name)

        primary_identifier_fingerprint = record.attributes['primary_identifier_fingerprint']

        new_uuid = ::Security::VulnerabilityUUID.generate(
          report_type: record.report_type,
          primary_identifier_fingerprint: primary_identifier_fingerprint,
          location_fingerprint: new_fingerprint,
          project_id: record.project_id
        )

        encoded_location_fingerprint = [new_fingerprint].pack('H*')

        record.update!(
          name: new_name,
          location_fingerprint: encoded_location_fingerprint,
          uuid: new_uuid
        )
      end
    end
  end
end
