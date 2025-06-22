# frozen_string_literal: true

class DuoCatalogServer < ApplicationRecord
  belongs_to :organization, class_name: 'Organizations::Organization'
  has_many :versions, class_name: 'DuoCatalogServerVersion', dependent: :destroy

  validates :server_name, presence: true, length: { maximum: 255 }
  validates :repository, presence: true, length: { maximum: 255 }
  validates :server_id, presence: true, length: { maximum: 255 }, uniqueness: true
  validates :server_name, uniqueness: { scope: :organization_id }

  def latest_version
    versions.find_by(is_latest: true)
  end

  def to_param
    id.to_s
  end
end
