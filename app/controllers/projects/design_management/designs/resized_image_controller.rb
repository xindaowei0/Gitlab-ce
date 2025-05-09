# frozen_string_literal: true

# Returns smaller sized design images
module Projects
  module DesignManagement
    module Designs
      class ResizedImageController < Projects::DesignManagement::DesignsController
        include ::DesignManagement::Designs::ResizedImagesActions
      end
    end
  end
end
