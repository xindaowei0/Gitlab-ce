# frozen_string_literal: true

class DependencyProxy::GroupSetting < ApplicationRecord
  belongs_to :group

  encrypts :identity, key_provider: ActiveRecord::Encryption::EnvelopeEncryptionKeyProvider.new
  encrypts :secret, key_provider: ActiveRecord::Encryption::EnvelopeEncryptionKeyProvider.new

  validates :group, presence: true
  validates :identity, presence: true, if: :secret?
  validates :secret, presence: true, if: :identity?

  def authorization_header
    return {} unless Feature.enabled?(:dependency_proxy_containers_docker_hub_credentials, group)
    return {} unless identity? && secret?

    authorization = ActionController::HttpAuthentication::Basic.encode_credentials(identity, secret)

    { Authorization: authorization }
  end
end
