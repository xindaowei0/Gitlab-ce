# frozen_string_literal: true

module Groups
  module DesignManagement
    class DesignsController < Groups::ApplicationController
      include ::DesignManagement::DesignActions

      private

      def container
        group
      end
    end
  end
end
