# frozen_string_literal: true

module Authn
  class OauthAccessTokenFinder
    def initialize(params = {}, current_user: nil)
      @params = params
      @current_user = current_user
    end

    def execute
      tokens = Doorkeeper::AccessToken.all
      tokens = by_users(tokens)
      tokens = by_revoked_state(tokens)
      tokens = by_created_before(tokens)
      tokens = by_created_after(tokens)
      tokens = by_expires_before(tokens)
      tokens = by_expires_after(tokens)
      tokens = by_search(tokens)
      sort(tokens)
    end

    private

    attr_reader :current_user, :params

    def by_users(tokens)
      return tokens unless @params[:users]

      tokens.for_users(@params[:users])
    end

    def by_revoked_state(tokens)
      return tokens unless params.has_key?(:revoked)

      params[:revoked] ? tokens.revoked : tokens.not_revoked
    end

    def by_created_before(tokens)
      return tokens unless params[:created_before]

      tokens.created_before(params[:created_before])
    end

    def by_created_after(tokens)
      return tokens unless params[:created_after]

      tokens.created_after(params[:created_after])
    end

    def by_expires_before(tokens)
      return tokens unless params[:expires_before]

      tokens.expires_before(params[:expires_before])
    end

    def by_expires_after(tokens)
      return tokens unless params[:expires_after]

      tokens.expires_after(params[:expires_after])
    end

    def by_search(tokens)
      return tokens unless params[:search]

      tokens.search(params[:search])
    end

    def sort(tokens)
      available_sort_orders = Doorkeeper::AccessToken.simple_sorts.keys

      return tokens unless available_sort_orders.include?(params[:sort])

      tokens.order_by(params[:sort])
    end
  end
end
