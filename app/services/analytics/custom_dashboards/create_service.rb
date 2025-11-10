# frozen_string_literal: true

module Analytics
  module CustomDashboards
    class CreateService
      include ::Gitlab::Allowable

      def initialize(current_user:, params:)
        @current_user = current_user
        @params = params
      end

      def execute
        dashboard = ::Analytics::CustomDashboard.new(params)
        dashboard.created_by_id = current_user.id
        dashboard.updated_by_id = current_user.id

        if dashboard.save
          ServiceResponse.success(payload: { dashboard: dashboard })
        else
          ServiceResponse.error(
            message: dashboard.errors.full_messages.to_sentence,
            payload: { errors: dashboard.errors.full_messages }
          )
        end
      end

      private

      attr_reader :current_user, :params
    end
  end
end
