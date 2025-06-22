# frozen_string_literal: true

class ProjectDuoCatalogResource < ApplicationRecord
  belongs_to :project
  belongs_to :duo_catalog_server_version

  has_one :duo_catalog_server, through: :duo_catalog_server_version

  validates :project, presence: true
  validates :duo_catalog_server_version, presence: true
  validates :project_id, uniqueness: { scope: :duo_catalog_server_version_id }

  scope :active, -> { where(is_active: true) }
  scope :by_project, ->(project_id) { where(project_id: project_id) }
  scope :by_server, ->(server_id) { joins(:duo_catalog_server_version).where(duo_catalog_server_versions: { duo_catalog_server_id: server_id }) }
  
  def mark_as_used!
    update(last_used_at: Time.current)
  end

  def server_name
    duo_catalog_server&.server_name
  end

  def version_string
    duo_catalog_server_version&.version_string
  end
end