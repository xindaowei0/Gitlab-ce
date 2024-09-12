# frozen_string_literal: true

class Groups::RedirectController < ::ApplicationController
  skip_before_action :authenticate_user!

  feature_category :groups_and_projects

  def redirect_from_id
    group = Group.find(params[:id])

    if can?(current_user, :read_group, group)
      redirect_to group
    else
      render_404
    end
  end
end
