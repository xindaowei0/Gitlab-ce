# frozen_string_literal: true

class VisualReviewToolbarController < ApplicationController
  def index
    vrt_asset_path = webpack_entrypoint_path('visualReviewToolbar', extension: 'chunk.js')

    redirect_to vrt_asset_path
  end
end
