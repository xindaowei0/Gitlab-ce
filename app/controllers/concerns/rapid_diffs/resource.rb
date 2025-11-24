# frozen_string_literal: true

module RapidDiffs
  module Resource
    extend ActiveSupport::Concern

    def diff_files_metadata
      return render_404 unless diffs_resource.present?

      render json: {
        diff_files: DiffFileMetadataEntity.represent(diffs_resource.raw_diff_files)
      }
    end

    def diffs_stats
      return render_404 unless diffs_resource.present?

      render json: RapidDiffs::DiffsStatsEntity.represent(
        diffs_resource,
        {
          email_path: email_format_path,
          diff_path: complete_diff_path
        }
      )
    end

    def diff_file
      return render_404 unless diffs_resource.present?

      old_path = diff_file_params[:old_path]
      new_path = diff_file_params[:new_path]
      ignore_whitespace_changes = Gitlab::Utils.to_boolean(diff_file_params[:ignore_whitespace_changes])
      full = Gitlab::Utils.to_boolean(diff_file_params[:full])

      options = {
        expanded: true,
        ignore_whitespace_change: ignore_whitespace_changes
      }

      diff_file = find_diff_file(options, old_path, new_path)
      return render_404 unless diff_file

      if diff_file.whitespace_only? && ignore_whitespace_changes
        options[:ignore_whitespace_change] = false
        diff_file = find_diff_file(options, old_path, new_path)
      end

      if full
        blob = diff_file.new_blob || diff_file.old_blob
        return head :payload_too_large if blob && blob_too_large?(blob)

        expand_diff_file_to_full!(diff_file)
      end

      render diff_file_component(diff_file: diff_file, parallel_view: diff_view == :parallel), layout: false
    end

    private

    def diffs_resource(options = {})
      raise NotImplementedError
    end

    def diff_file_component(base_args)
      ::RapidDiffs::DiffFileComponent.new(**base_args)
    end

    def find_diff_file(extra_options, old_path, new_path)
      with_custom_diff_options do |options|
        options[:paths] = [old_path, new_path].compact
        diffs_resource(**options.merge(extra_options)).diff_files.first
      end
    end

    # When overridden this mthod should return a path to view diffs in an email-friendly format.
    def email_format_path
      nil
    end

    # When overridden this method should return a path to view the complete diffs in the UI.
    def complete_diff_path
      nil
    end

    def expand_diff_file_to_full!(diff_file)
      blob = diff_file.new_blob || diff_file.old_blob
      return unless blob
      return if blob.binary_in_repo?

      presenter = Blobs::UnfoldPresenter.new(blob, { full: true })
      blob_lines = presenter.diff_lines(with_positions_and_indent: true).to_a

      expanded_lines = convert_expand_lines(diff_file.diff_lines, blob_lines)

      diff_file.highlighted_diff_lines = Gitlab::Diff::Highlight.new(
        expanded_lines,
        repository: diff_file.repository
      ).highlight
    end

    # Replicate the existing frontend full file convertExpandedLines method
    # https://gitlab.com/gitlab-org/gitlab/-/blob/65c38f43458b2224ed25d89628b150584cd8de9c/app/assets/javascripts/diffs/store/utils.js#L514
    def convert_expand_lines(diff_lines, blob_lines)
      return [] if diff_lines.empty?

      result = []

      diff_lines.each_with_index do |line, i|
        if line.type == 'match'
          # Fix: Check if i > 0 to avoid getting the last element when i=0
          before_line = i > 0 ? diff_lines[i - 1] : nil
          after_line = diff_lines[i + 1]

          before_index = before_line&.new_pos || 0
          after_index = (after_line&.new_pos || (blob_lines.length + 1)) - 1

          result.concat(blob_lines[before_index...after_index])
        else
          result << line
        end
      end

      # No trailing lines - match frontend behavior exactly
      result
    end

    def blob_too_large?(blob)
      blob.raw_size > Gitlab::CurrentSettings.diff_max_patch_bytes
    end

    def diff_file_params
      params.permit(:old_path, :new_path, :ignore_whitespace_changes, :view, :full)
    end
  end
end
