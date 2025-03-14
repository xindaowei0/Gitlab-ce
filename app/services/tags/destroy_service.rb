# frozen_string_literal: true

module Tags
  class DestroyService < BaseService
    def execute(tag_name, skip_find: false)
      repository = project.repository
      tag = repository.find_tag(tag_name) unless skip_find

      return failed_to_remove_tag_error unless tag && allowed_to_delete?(tag)

      expected_old_oid = tag&.dereferenced_target&.id

      if repository.rm_tag(tag_name, user: current_user, expected_old_oid: expected_old_oid)
        destroy_releases(tag_name)
        unlock_artifacts(tag_name)
        success('Tag was removed')
      else
        failed_to_remove_tag_error
      end
    rescue Gitlab::Git::PreReceiveError => ex
      error("Pre-receive error: #{ex.message}")
    rescue Gitlab::Git::CommandError => ex
      error("Command error: #{ex.message}")
    end

    def error(message, return_code = 400)
      super(message).merge(return_code: return_code)
    end

    def success(message)
      super().merge(message: message)
    end

    private

    def allowed_to_delete?(tag)
      Ability.allowed?(current_user, :delete_tag, tag)
    end

    def failed_to_remove_tag_error
      error('Failed to remove tag')
    end

    def destroy_releases(tag_name)
      Releases::DestroyService.new(project, current_user, tag: tag_name).execute
    end

    def unlock_artifacts(tag_name)
      Ci::RefDeleteUnlockArtifactsWorker.perform_async(project.id, current_user.id, "#{::Gitlab::Git::TAG_REF_PREFIX}#{tag_name}")
    end
  end
end
