# frozen_string_literal: true
module ContainerRegistry
  class TagPolicy < BasePolicy
    delegate { @subject.repository }

    condition(:protected_tag_for_delete) do
      next if @user.can_admin_all_resources?

      pr = @subject.protection_rule
      next unless pr.minimum_access_level_for_delete

      max_access = @user.max_member_access_for_project(@subject.repository.project_id)
      pr.delete_restricted?(max_access)
    end

    rule { protected_tag_for_delete }.policy do
      prevent :destroy_container_image
    end
  end
end
