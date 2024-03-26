# frozen_string_literal: true

class Packages::Debian::ProjectComponentFile < ApplicationRecord
  def self.container_type
    :project
  end

  include Packages::Debian::ComponentFile

  delegate :project, :project_id, to: :component
  delegate :root_namespace, to: :project
end
