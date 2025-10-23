# frozen_string_literal: true

module Users
  class ProjectStudio
    def initialize(user)
      @user = user
    end

    def enabled?
      true
    end

    def available?
      true
    end

    private

    attr_accessor :user

    def has_early_access?
      user.user_preference.early_access_studio_participant? && Feature.enabled?(:project_studio_early_access, user)
    end
  end
end
