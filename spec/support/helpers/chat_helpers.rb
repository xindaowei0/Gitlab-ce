# frozen_string_literal: true

module ChatHelpers
  # allows for correct namespace for snowplow events depending on resource type
  def self.get_namespace_from_resource(resource)
    return if resource.nil? || resource.is_a?(User)

    resource.project.group
  end
end
