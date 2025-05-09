# frozen_string_literal: true

# Returns full-size design images
module Projects
  module DesignManagement
    module Designs
      class RawImagesController < Projects::DesignManagement::DesignsController
        include ::DesignManagement::Designs::RawImagesActions
      end
    end
  end
end
