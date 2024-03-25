# frozen_string_literal: true

module ContainerRegistry
  class ManifestPolicy < BasePolicy
    delegate { @subject.repository }
  end
end
