# frozen_string_literal: true

class Profiles::GroupsController < Profiles::ApplicationController
  include RoutableActions

  def update
    group        = find_routable!(Group, params[:id])
    group_member = current_user.group_members.find_by(group: group) # rubocop: disable CodeReuse/ActiveRecord

    if group_member.update(update_params)
      flash[:notice] = "Notification settings for #{group.name} saved"
    else
      flash[:alert] = "Failed to save new settings for #{group.name}"
    end

    redirect_back_or_default(default: profile_notifications_path)
  end

  private

  def update_params
    params.require(:group_member).permit(:notification_email)
  end
end
