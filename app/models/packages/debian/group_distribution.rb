# frozen_string_literal: true

class Packages::Debian::GroupDistribution < ApplicationRecord
  def self.container_type
    :group
  end

  include Packages::Debian::Distribution

  delegate :root_ancestor, to: :group

  alias_method :root_namespace, :root_ancestor

  def packages
    Packages::Package
      .for_projects(group.all_projects.public_only)
      .debian
      .with_debian_codename(codename)
  end
end
