# frozen_string_literal: true

module Projects
  module Packages
    class PackagesController < Projects::ApplicationController
      include PackagesAccess

      feature_category :package_registry
      urgency :low

      def index; end

      # The show action renders index to allow frontend routing to work on page refresh
      def show
        @id = package_params[:id]
        render :index
      end

      private

      def package_params
        params.permit(:id)
      end
    end
  end
end
