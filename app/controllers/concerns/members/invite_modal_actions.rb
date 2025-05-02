# frozen_string_literal: true

module Members
  module InviteModalActions
    extend ActiveSupport::Concern

    def invite_search
      users = Members::InviteUsersFinder.new(current_user, source, search_params).execute
        .page(page)
        .per(per_page)

      render json: UserSerializer.new.represent(users)
    end

    private

    def page
      (pagination_params[:page] || 1).to_i
    end

    def per_page
      (pagination_params[:per_page] || 20).to_i
    end

    def search_params
      params.permit(:search).merge(
        without_project_bots: true,
        active: true
      )
    end
  end
end
