# frozen_string_literal: true

module Gitlab
  module Graphql
    module Loaders
      # Suitable for use to find resources that expose `where_full_path_in`,
      # such as Project, Group, Namespace
      # full path is always converted to lowercase for case-insensitive results
      class FullPathModelLoader
        attr_reader :model_class, :full_path

        def initialize(model_class, full_path)
          @model_class = model_class
          @full_path = full_path.downcase
        end

        def find
          BatchLoader::GraphQL.for(full_path).batch(key: model_class) do |full_paths, loader, args|
            routes = Route.select(:namespace_id).by_paths(full_paths.map(&:downcase))

            scope = case args[:key]&.name
                    when 'Project'
                      # when we look for Project by path, we should not be returning a Group even if we find a
                      # match by path, so we filter routes by source_type
                      model_class.by_project_namespace(routes.for_routable_type('Project')).with_route
                    when 'Group'
                      # when we look for Group by path, we should not be returning a Project even if we find a
                      # match by path, so we filter routes by source_type
                      model_class.id_in(routes.for_routable_type('Namespace')).with_route
                    else
                      # when we look for Namespace by path, it can be a Group, Project, ProjectNamespace or
                      # User namespace so we return whatever match by path we find
                      model_class.id_in(routes).with_route
                    end

            scope.each do |model_instance|
              loader.call(model_instance.full_path.downcase, model_instance)
            end
          end
        end
      end
    end
  end
end
