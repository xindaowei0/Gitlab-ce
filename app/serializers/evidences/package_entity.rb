# frozen_string_literal: true

module Evidences
  class PackageEntity < Grape::Entity
    expose :id
    expose :name
    expose :version
    expose :package_type
    expose :created_at
    expose :url do |package|
      Gitlab::Routing.url_helpers.project_package_url(package.project, package)
    end
  end
end
