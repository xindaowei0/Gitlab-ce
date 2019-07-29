# frozen_string_literal: true

class ProtectedPathsParser
  def initialize(protected_paths)
    @protected_paths = protected_paths.empty? ? default_protected_paths : protected_paths
  end

  def execute
    protected_paths.map! do |protected_path|
      if protected_path.start_with?('/')
        protected_path
      else
        "/#{protected_path}"
      end
    end
  end

  private

  attr_reader :protected_paths

  def default_protected_paths
    [
      '/users/password',
      '/users/sign_in',
      '/api/v3/session.json',
      '/api/v3/session',
      '/api/v4/session.json',
      '/api/v4/session',
      '/users',
      '/users/confirmation',
      '/unsubscribes/',
      '/import/github/personal_access_token'
    ]
  end
end
