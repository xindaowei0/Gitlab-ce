# frozen_string_literal: true

module DesignManagement
  class DesignService < ::BaseService
    def initialize(container, user, params = {})
      super

      @issue = params.fetch(:issue)
      @container = container
    end

    # Accessors common to all subclasses:

    attr_reader :issue, :container

    def target_branch
      repository.root_ref || Gitlab::DefaultBranch.value(object: container)
    end

    def collection
      issue.design_collection
    end
    alias_method :design_collection, :collection

    def repository
      collection.repository
    end

    def project
      issue.project
    end
  end
end
