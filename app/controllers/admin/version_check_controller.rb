# frozen_string_literal: true

class Admin::VersionCheckController < Admin::ApplicationController
  feature_category :not_owned # rubocop:todo Gitlab/AvoidFeatureCategoryNotOwned

  def version_check
    response = VersionCheckHelper.gitlab_version_check

    expires_in 1.minute if response
    render json: response
  end
end
