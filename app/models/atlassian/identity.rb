# frozen_string_literal: true

module Atlassian
  class Identity < ApplicationRecord
    include Gitlab::EncryptedAttribute

    self.table_name = 'atlassian_identities'

    belongs_to :user

    validates :extern_uid, presence: true, uniqueness: true
    validates :user, presence: true, uniqueness: true

    encrypts :token

    encrypts :refresh_token
  end
end
