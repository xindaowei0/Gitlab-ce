# frozen_string_literal: true

module Boards
  module Lists
    class UpdateService < Boards::BaseService
      def execute(list)
        list.update_settings_for(user, collapsed: collapsed?)
      end

      def collapsed?
        return false unless params[:collapsed]

        Gitlab::Utils.to_boolean([params[:collapsed])
      end
    end
  end
end
