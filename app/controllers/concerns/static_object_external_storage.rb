module StaticObjectExternalStorage
  extend ActiveSupport::Concern

  included do
    include ApplicationHelper
  end

  def redirect_to_external_storage
    external_storage_url = Gitlab::CurrentSettings.static_objects_external_storage_url.presence
    return unless external_storage_url

    redirect_to external_storage_url_if_possible(request.path, @project)
  end

  def external_storage_request?
    request.headers['X-Gitlab-External-Storage-Token'] == Gitlab::CurrentSettings.static_objects_external_storage_auth_token
  end
end
