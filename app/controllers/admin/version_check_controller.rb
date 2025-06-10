# frozen_string_literal: true

class Admin::VersionCheckController < Admin::ApplicationController
  feature_category :not_owned # rubocop:todo Gitlab/AvoidFeatureCategoryNotOwned -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669

  include VersionCheckHelper

  def version_check
    response = gitlab_version_check

    expires_in 1.minute if response
    render json: response
  end
end
