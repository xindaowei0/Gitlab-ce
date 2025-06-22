# frozen_string_literal: true

class DuoCatalogServerVersion < ApplicationRecord
  belongs_to :duo_catalog_server

  validates :version_string, presence: true, length: { maximum: 255 }
  validates :version_string, uniqueness: { scope: :duo_catalog_server_id }

  before_save :update_latest_flag, if: :is_latest_changed?

  def to_param
    id.to_s
  end

  private

  def update_latest_flag
    return unless is_latest?

    # If this version is being marked as latest, unmark all other versions
    duo_catalog_server.versions.where.not(id: id).update_all(is_latest: false)
  end
end
