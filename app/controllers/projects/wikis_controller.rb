# frozen_string_literal: true

class Projects::WikisController < Projects::ApplicationController
  include WikiActions

  urgency :low

  alias_method :container, :project

  feature_category :wiki

  before_action do
    push_force_frontend_feature_flag(:glql_integration,
      project&.feature_flag_enabled_for_self_or_ancestor?(:glql_integration))
  end
end
