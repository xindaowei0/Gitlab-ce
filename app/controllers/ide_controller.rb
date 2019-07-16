# frozen_string_literal: true

class IdeController < ApplicationController
  layout 'fullscreen'

  def index
    Gitlab::UsageDataCounters::WebIdeCounter.increase_views_count
  end
end
