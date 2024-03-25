# frozen_string_literal: true

module ContainerRegistry
  class Manifest
    attr_reader :repository, :reference

    def initialize(repository, reference)
      @repository = repository
      @reference = reference
    end

    def payload
      repository.client.repository_manifest(repository.path, reference)
    end
  end
end
