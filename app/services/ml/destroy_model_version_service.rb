# frozen_string_literal: true

module Ml
  class DestroyModelVersionService
    def initialize(model_version, user)
      @model_version = model_version
      @user = user
    end

    def execute
      if model_version.package.present?
        result = ::Packages::MarkPackageForDestructionService
                   .new(container: model_version.package, current_user: @user)
                   .execute

        return ServiceResponse.error(message: result.message) unless result.success?
      end

      return ServiceResponse.error(message: 'Could not destroy the model version') unless model_version.destroy

      ServiceResponse.success
    end

    private

    attr_reader :model_version, :user
  end
end
