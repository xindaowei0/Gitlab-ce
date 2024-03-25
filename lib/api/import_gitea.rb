# frozen_string_literal: true

module API
  class ImportGitea < ::API::ImportGithub
    extend ::Gitlab::Utils::Override
    before { authenticate! }

    helpers ::API::Helpers::ImportGiteaHelpers

    desc 'Import a Gitea project' do
      detail 'This feature is experimental'
      success code: 201, model: ::ProjectEntity
      failure [
        { code: 400, message: 'Bad request' },
        { code: 401, message: 'Unauthorized' },
        { code: 403, message: 'Forbidden' },
        { code: 422, message: 'Unprocessable entity' },
        { code: 503, message: 'Service unavailable' }
      ]
      tags ['project_import_gitea']
    end
    params do
      requires :personal_access_token, type: String, desc: 'Gitea personal access token'
      requires :repo_id, type: Integer, desc: 'Gitea repository ID'
      optional :new_name, type: String, desc: 'New repo name'
      requires :target_namespace, type: String, allow_blank: false, desc: 'Namespace or group to import repository into'
      optional :gitea_host_url, type: String, desc: 'Gitea Host url'
      optional :optional_stages, type: Hash, desc: 'Optional stages of import to be performed'
      optional :timeout_strategy, type: String, values: ::ProjectImportData::TIMEOUT_STRATEGIES,
        desc: 'Strategy for behavior on timeouts'
    end
    post 'import/gitea' do
      result = Import::GithubService.new(client, current_user, params).execute(access_params, provider)

      if result[:status] == :success
        present ProjectSerializer.new.represent(result[:project])
      else
        status result[:http_status]
        { errors: result[:message] }
      end
    end
  end
end
