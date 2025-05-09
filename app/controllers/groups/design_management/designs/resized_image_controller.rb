# frozen_string_literal: true

# Returns smaller sized design images
module Groups
  module DesignManagement
    module Designs
      class ResizedImageController < Groups::DesignManagement::DesignsController
        include ::DesignManagement::Designs::ResizedImagesActions
      end
    end
  end
end
