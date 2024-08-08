# frozen_string_literal: true

module Projects
  module MergeRequests
    class DiffsStreamController < Projects::MergeRequests::ApplicationController
      include ActionController::Live

      urgency :low, [:diffs]

      # rubocop: disable Metrics/AbcSize -- WIP
      def diffs
        return render_404 unless ::Feature.enabled?(:rapid_diffs, current_user, type: :wip)

        stream_headers

        offset = params[:offset].to_i

        if params[:diff_blobs]
          changed_paths = project
            .repository
            .find_changed_paths([
              Gitlab::Git::DiffTree.new(
                @merge_request.diff_refs.base_sha,
                @merge_request.diff_refs.head_sha
              )
            ], find_renames: true)

          changed_paths.each_slice(50) do |changed_paths_slice|
            blob_ids = changed_paths_slice.map do |changed_path|
              Gitaly::DiffBlobsRequest::BlobPair.new(
                left_blob: changed_path.old_blob_id,
                right_blob: changed_path.new_blob_id
              )
            end

            diff_blobs = project
              .repository
              .diff_blobs(blob_ids, patch_bytes_limit: Gitlab::Git::Diff.patch_hard_limit_bytes)

            diff_blobs.each do |blob|
              changed_path = changed_paths_slice.find do |cp|
                blob.left_blob_id == cp.old_blob_id && blob.right_blob_id == cp.new_blob_id
              end

              diff_attrs = {
                diff: blob.patch,
                new_path: changed_path.path,
                old_path: changed_path.old_path,
                a_mode: changed_path.old_mode,
                b_mode: changed_path.new_mode,
                new_file: changed_path.status == :ADDED,
                renamed_file: changed_path.status == :RENAMED,
                deleted_file: changed_path.status == :DELETED,
                too_large: blob.over_patch_bytes_limit
              }

              diff = Gitlab::Git::Diff.new(diff_attrs)
              diff_file = Gitlab::Diff::File.new(
                diff,
                repository: project.repository,
                diff_refs: @merge_request.diff_refs
              )

              response.stream.write(
                render_to_string(
                  ::RapidDiffs::DiffFileComponent.new(diff_file: diff_file),
                  layout: false
                )
              )
            end
          end
        else
          @merge_request.diffs_for_streaming(offset_index: offset).diff_files.each do |diff|
            response.stream.write(
              render_to_string(
                ::RapidDiffs::DiffFileComponent.new(diff_file: diff),
                layout: false
              )
            )
          end
        end
      rescue StandardError => e
        response.stream.write e.message
      ensure
        response.stream.close
      end
    end
    # rubocop: enable Metrics/AbcSize
  end
end
