# frozen_string_literal: true

module Projects
  class CommitDiffsStreamController < Projects::CommitController
    include ActionController::Live

    before_action :define_commit_vars, only: [:diffs]

    urgency :low, [:diffs]

    def diffs
      return render_404 unless ::Feature.enabled?(:rapid_diffs, current_user, type: :wip)

      stream_headers

      stream_diff_files
    rescue StandardError => e
      Gitlab::AppLogger.error("Error streaming diffs: #{e.message}")
      response.stream.write e.message
    ensure
      response.stream.close
    end

    private

    def stream_diff_files
      @diffs.diff_files.each do |diff_file|
        response.stream.write(render_diff_file(diff_file))
      end
    end

    def render_diff_file(diff_file)
      render_to_string(
        ::RapidDiffs::DiffFileComponent.new(diff_file: diff_file, parallel_view: view == :parallel),
        layout: false
      )
    end

    def view
      helpers.diff_view
    end
  end
end
