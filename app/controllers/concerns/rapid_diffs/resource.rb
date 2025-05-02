# frozen_string_literal: true

module RapidDiffs
  module Resource
    extend ActiveSupport::Concern

    def diffs_stream_url(resource, offset = nil, diff_view = nil)
      return if offset && offset > resource.diffs_for_streaming.diff_files.count

      diffs_stream_resource_url(resource, offset, diff_view)
    end

    def diff_files_metadata
      return render_404 unless rapid_diffs_enabled?
      return render_404 unless diffs_resource.present?

      render json: {
        diff_files: DiffFileMetadataEntity.represent(diffs_resource.raw_diff_files)
      }
    end

    def diffs_stats
      return render_404 unless rapid_diffs_enabled?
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
      return render_404 unless rapid_diffs_enabled?
      return render_404 unless diffs_resource.present?

      path = safe_params[:path]
      return render_404 unless path.present?

      full_file_context = Gitlab::Utils.to_boolean(safe_params[:full], default: false)
      ignore_whitespace_changes = Gitlab::Utils.to_boolean(safe_params[:ignore_whitespace_changes])

      diff_file = diffs_resource.diff_files.find { |file| file.file_path == path }
      return render_404 unless diff_file

      unless full_file_context
        diff_file = with_custom_diff_options do |options|
          options[:expanded] = true if diff_file.collapsed?
          options[:ignore_whitespace_change] = ignore_whitespace_changes
          options[:ignore_whitespace_change] = true if diff_file.whitespace_only?

          diffs_resource.diff_files.find { |file| file.file_path == path }
        end
      end

      render_component(diff_file: diff_file, parallel_view: safe_params[:view] == :parallel)
    end

    private

    def rapid_diffs_enabled?
      ::Feature.enabled?(:rapid_diffs, current_user, type: :wip)
    end

    def diffs_resource
      raise NotImplementedError
    end

    def diffs_component
      ::RapidDiffs::DiffFileComponent
    end

    # When overridden this method should return extra arguments required to render in render_component.
    def render_component_args
      {}
    end

    def render_component(base_args)
      diffs_component.new(**base_args.merge(render_component_args))
        .render_in(view_context)
    end

    def diffs_stream_resource_url(resource, offset, diff_view)
      raise NotImplementedError
    end

    # When overridden this mthod should return a path to view diffs in an email-friendly format.
    def email_format_path
      nil
    end

    # When overridden this method should return a path to view the complete diffs in the UI.
    def complete_diff_path
      nil
    end

    def safe_params
      params.permit(:path, :full, :ignore_whitespace_changes, :view)
    end
  end
end
