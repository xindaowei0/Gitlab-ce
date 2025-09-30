# frozen_string_literal: true

class GpgKeySubkey < ApplicationRecord
  include ShaAttribute
  include Cells::Unique

  cells_unique_attribute :fingerprint, type: BUCKET_TYPE::UNSPECIFIED
  cells_config owner_type: OWNER_TYPE::UNSPECIFIED, source_table: SOURCE_TABLE::UNSPECIFIED

  sha_attribute :keyid
  sha_attribute :fingerprint

  belongs_to :gpg_key

  validates :gpg_key_id, presence: true
  validates :fingerprint, :keyid, presence: true, uniqueness: true

  delegate :key, :user, :user_infos, :verified?, :verified_user_infos,
    :verified_and_belongs_to_email?, to: :gpg_key

  def keyid
    super&.upcase
  end

  def fingerprint
    super&.upcase
  end
end
