# frozen_string_literal: true

class AcmeChallengesController < ActionController::Base
  rescue_from ActiveRecord::RecordNotFound do
    head :not_found
  end

  def show
    domain = PagesDomain.find_by_domain!(params[:domain])
    acme_order = domain.acme_orders.find_by_challenge_token!(params[:token].to_s)

    render plain: acme_order.challenge_file_content, content_type: 'text/plain'
  end
end
