# frozen_string_literal: true

module Development
  class FrontendComponentsController < ApplicationController
    feature_category :not_owned # rubocop:todo Gitlab/AvoidFeatureCategoryNotOwned -- Development Fork
  end
end
