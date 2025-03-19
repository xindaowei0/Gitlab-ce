# frozen_string_literal: true

module Users
  class UnbanService < BannedUserBaseService
    extend ::Gitlab::Utils::Override

    private

    def update_user(user)
      user.unban
    end

    def valid_state?(user)
      user.banned?
    end

    def action
      :unban
    end

    def unhide_projects(user)
      AntiAbuse::UnhideBannedUserProjectsWorker.perform_async(user.id)
    end

    override :after_execute
    def after_execute(user)
      super

      unhide_projects(user)
    end
  end
end

Users::UnbanService.prepend_mod_with('Users::UnbanService')
