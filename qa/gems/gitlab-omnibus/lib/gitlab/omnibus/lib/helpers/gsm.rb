require "google/cloud/secret_manager"

module Gitlab
  module Omnibus
    module Deployment
      module SecretManager
        class Client
          def initialize(project_id)
            @client = Google::Cloud::SecretManager.secret_manager_service
            @project_id = project_id
          end

          def access_secret(secret_name)
            secret_path = "projects/#{@project_id}/secrets/#{secret_name}/versions/latest"
            response = @client.access_secret_version(name: secret_path)
            response.payload.data
          rescue Google::Cloud::Error => e
            raise "Failed to access secret #{secret_name}: #{e.message}"
          end
        end
      end
    end
  end
end
