# frozen_string_literal: true

# Returns full-size design images
module Groups
  module DesignManagement
    module Designs
      class RawImagesController < Groups::DesignManagement::DesignsController
        include ::DesignManagement::Designs::RawImagesActions
      end
    end
  end
end
