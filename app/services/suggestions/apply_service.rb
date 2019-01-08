# frozen_string_literal: true

module Suggestions
  class ApplyService < ::BaseService
    MAX_RETRIES = 2

    def initialize(current_user)
      @current_user = current_user
    end

    def execute(suggestion)
      unless suggestion.appliable?
        return error('Suggestion is not appliable')
      end

      retries ||= 0

      apply(suggestion)
    rescue Files::UpdateService::FileChangedError
      retry if (retries += 1) < MAX_RETRIES
    end

    private

    def apply(suggestion)
      params = file_update_params(suggestion)
      result = ::Files::UpdateService.new(suggestion.project, @current_user, params).execute

      if result[:status] == :success
        suggestion.update(commit_id: result[:result], applied: true)
      end

      result
    end

    def file_update_params(suggestion)
      file_path = suggestion.file_path
      branch_name = suggestion.branch
      blob = suggestion.latest_branch_blob
      file_content = new_file_content(suggestion, blob)
      commit_message = "Apply suggestion to #{file_path}"

      {
        file_path: file_path,
        branch_name: branch_name,
        start_branch: branch_name,
        commit_message: commit_message,
        file_content: file_content,
        latest_commit_sha: blob.commit_id
      }
    end

    def new_file_content(suggestion, blob)
      range = suggestion.from_line_index..suggestion.to_line_index

      blob.load_all_data!
      content = blob.data.lines
      content[range] = suggestion.to_content

      content.join
    end
  end
end
