# frozen_string_literal: true

module Explore
  class DashboardsController < Explore::ApplicationController
    def show; end

    def index
      render 'show'
    end
  end
end
