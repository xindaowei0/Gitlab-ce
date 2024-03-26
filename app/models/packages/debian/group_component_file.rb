# frozen_string_literal: true

class Packages::Debian::GroupComponentFile < ApplicationRecord
  def self.container_type
    :group
  end

  include Packages::Debian::ComponentFile

  delegate :group, to: :component
  delegate :root_ancestor, to: :group

  alias_method :root_namespace, :root_ancestor
end
