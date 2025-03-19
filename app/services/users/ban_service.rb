# frozen_string_literal: true

module Users
  class BanService < BannedUserBaseService
    extend ::Gitlab::Utils::Override

    private

    def update_user(user)
      user.ban
    end

    def valid_state?(user)
      user.active?
    end

    def action
      :ban
    end

    override :after_execute
    def after_execute(user)
      super

      ban_duplicate_users(user)
      hide_projects(user)
    end

    def ban_duplicate_users(user)
      AntiAbuse::BanDuplicateUsersWorker.perform_async(user.id)
    end

    def hide_projects(user)
      AntiAbuse::HideBannedUserProjectsWorker.perform_async(user.id)
    end
  end
end

Users::BanService.prepend_mod_with('Users::BanService')
