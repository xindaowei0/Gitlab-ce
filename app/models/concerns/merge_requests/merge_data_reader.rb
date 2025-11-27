# frozen_string_literal: true

module MergeRequests
  module MergeDataReader
    include Gitlab::Utils::StrongMemoize

    MergeRequest::MERGE_DATA_ATTRIBUTES.each do |attr|
      # We need to override the getters for these attributes so that we can verify
      #   the column in merge_request equals the value in merge_data while we migrate
      #   to merge_data. We should log and update merge_data if we find a mismatch.
      #
      # These are getting prepended to handle existing override within merge_request such as merged_commit_sha.
      define_method(attr) do
        value_on_merge_request = super()

        return value_on_merge_request if new_record? || !should_read_from_merge_data?

        if merge_data.blank?
          Gitlab::AppLogger.warn(
            message: "Missing merge_data record",
            merge_request_id: id,
            attribute: attr
          )

          run_after_commit_or_now { MergeRequests::SyncMergeDataWorker.perform_async(id) }
        else
          # rubocop:disable GitlabSecurity/PublicSend -- temporary manual delegation
          value_on_merge_data = merge_data.send(attr)
          # rubocop:enable GitlabSecurity/PublicSend

          unless value_on_merge_data == value_on_merge_request
            Gitlab::AppLogger.warn(
              message: "MergeData mismatch detected",
              merge_request_id: id,
              attribute: attr,
              value_on_merge_request: value_on_merge_request,
              value_on_merge_data: value_on_merge_data
            )

            run_after_commit_or_now { MergeRequests::SyncMergeDataWorker.perform_async(id) }
          end
        end

        value_on_merge_request
      end
    end

    def should_read_from_merge_data?
      Feature.enabled?(:merge_requests_merge_data_simple_reads, project)
    end
    strong_memoize_attr :should_read_from_merge_data?
  end
end
