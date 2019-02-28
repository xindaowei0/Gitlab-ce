# frozen_string_literal: true

module Gitlab
  module Kubernetes
    module Helm
      HELM_VERSION = "2.12.3"
      KUBECTL_VERSION = "1.11.7"
      NAMESPACE = "gitlab-managed-apps"
      SERVICE_ACCOUNT = "tiller"
      CLUSTER_ROLE_BINDING = "tiller-admin"
      CLUSTER_ROLE = "cluster-admin"
    end
  end
end
