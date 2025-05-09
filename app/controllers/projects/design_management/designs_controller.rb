# frozen_string_literal: true

module Projects
  module DesignManagement
    class DesignsController < Projects::ApplicationController
      include ::DesignManagement::DesignActions

      private

      def container
        project
      end
    end
  end
end
