# frozen_string_literal: true

module Analytics
  class CustomDashboardPolicy < ::BasePolicy
    delegate { @subject.organization }

    rule { can?(:read_organization) }.enable :read_custom_dashboard
  end
end
