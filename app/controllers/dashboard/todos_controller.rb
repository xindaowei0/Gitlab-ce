# frozen_string_literal: true

class Dashboard::TodosController < Dashboard::ApplicationController
  feature_category :notifications
  urgency :low

  def index; end
end
