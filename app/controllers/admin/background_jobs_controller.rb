# frozen_string_literal: true

module Admin
  class BackgroundJobsController < ApplicationController
    feature_category :not_owned # rubocop:todo Gitlab/AvoidFeatureCategoryNotOwned -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669 -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  end
end
