# frozen_string_literal: true

class AiChecksController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_group_access!

  def index
    group = find_group
    @ai_enabled = check_ai_enabled(group)

    respond_to do |format|
      format.html
      format.json { render json: { ai_enabled: @ai_enabled } }
    end
  end

  private

  def find_group
    Group.find_by_full_path(params[:group_path])
  end

  def check_ai_enabled(group)
    return false unless group

    # Check if the group has a valid subscription
    subscription = group.closest_gitlab_subscription

    # AI is enabled for Ultimate and Premium tiers
    subscription&.plan_name&.in?(['ultimate', 'premium'])
  end

  def authorize_group_access!
    group = find_group
    return render_404 unless group

    unless can?(current_user, :read_group, group)
      render_403
    end
  end
end