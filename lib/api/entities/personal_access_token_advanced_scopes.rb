# frozen_string_literal: true

module API
  module Entities
    class PersonalAccessTokenAdvancedScopes < Grape::Entity
      expose :methods, documentation: { type: 'array', example: %w[GET POST] }
      expose :path_regex, documentation: { type: 'string', example: '^/api/v4/user$' }
    end
  end
end
