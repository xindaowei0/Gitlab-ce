# frozen_string_literal: true

# This module is used to augment the GCS signed URL with metadata that is used for auditing purposes.
# The uploader that includes this module should have a `model` method that returns the model instance that the uploader
# is attached to. The model instance should respond to `root_namespace`, and `size` methods, and `project_id` method if
# the model instance is linked to a project.
module Packages
  module GcsSignedUrlMetadata
    def url(...)
      return super unless fog_credentials[:provider] == 'Google'

      uri = Addressable::URI.parse(super)
      query_params = uri.query_values || {}
      query_params.merge!(
        'x-goog-custom-audit-gitlab-project' => model.try(:project_id),
        'x-goog-custom-audit-gitlab-namespace' => model.root_namespace.id,
        'x-goog-custom-audit-gitlab-size-bytes' => model.size
      ).compact!
      uri.query_values = query_params
      uri.to_s
    rescue StandardError
      super
    end
  end
end
