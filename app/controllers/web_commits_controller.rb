# frozen_string_literal: true

# Dedicated controller for commits created via web UI
class WebCommitsController < ApplicationController # rubocop:disable Gitlab/NamespacedClass -- No relevant product domain exists
  GITALY_UNAVAILABLE_MSG = 'The git server, Gitaly, is not available at this time. Please contact your administrator.'
  GITALY_PUBLIC_KEY_CACHE_KEY = 'gitaly_public_key'

  skip_before_action :authenticate_user!

  rescue_from GRPC::Unavailable, GRPC::DeadlineExceeded, with: :handle_gitaly_unavailable

  def public_key
    public_key = Rails.cache.fetch(GITALY_PUBLIC_KEY_CACHE_KEY, expires_in: 1.hour.to_i) do
      fetch_public_key
    end

    render plain: public_key
  end

  private

  def fetch_public_key
    storage = ::Gitlab::GitalyClient.random_storage
    server_signature = ::Gitlab::GitalyClient::ServerService.new(storage).server_signature

    server_signature.public_key
  end

  def handle_gitaly_unavailable(exception)
    Gitlab::ErrorTracking.track_exception(exception, controller: self.class.name, method: __method__)

    render plain: GITALY_UNAVAILABLE_MSG, status: :service_unavailable
  end
end
