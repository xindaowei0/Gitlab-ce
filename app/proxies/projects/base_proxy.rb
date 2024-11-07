# frozen_string_literal: true

module Projects
  class BaseProxy
    attr_reader :project

    def initialize(project)
      @project = project
    end
  end
end
