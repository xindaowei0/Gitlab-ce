# frozen_string_literal: true

class Projects::ConfluencesController < Projects::ApplicationController
  before_action :ensure_confluence

  feature_category :not_owned # rubocop:todo Gitlab/AvoidFeatureCategoryNotOwned -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669

  def show; end

  private

  def ensure_confluence
    render_404 unless project.has_confluence?
  end
end
