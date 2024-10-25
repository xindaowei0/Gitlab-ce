# frozen_string_literal: true

module Issuables
  class ClosedByFilter < BaseFilter
    def filter(issuables)
      return issuables unless closed_by_id?

      issuables.where(closed_by_id: closed_by_id)
    end

    private

    def closed_by_id
      params[:closed_by_id]
    end

    def closed_by_id?
      closed_by_id.present?
    end
  end
end
