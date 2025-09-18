# frozen_string_literal: true

module Projects
  class CompareDiffsStreamController < Projects::CompareController
    include RapidDiffs::StreamingResource

    private

    def resource
      compare
    end

    def diff_file_component(diff_file)
      ::RapidDiffs::CompareRevisionsDiffFileComponent.new(diff_file: diff_file, parallel_view: view == :parallel)
    end

    def diff_files_collection(diff_files)
      ::RapidDiffs::CompareRevisionsDiffFileComponent.with_collection(diff_files, parallel_view: view == :parallel)
    end
  end
end
