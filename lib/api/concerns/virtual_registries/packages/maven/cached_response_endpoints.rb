# frozen_string_literal: true

module API
  module Concerns
    module VirtualRegistries
      module Packages
        module Maven
          module CachedResponseEndpoints
            extend ActiveSupport::Concern

            included do
              include ::API::PaginationParams

              desc 'List maven virtual registry upstream cached responses' do
                detail 'This feature was introduced in GitLab 17.4. \
                      This feature is currently in experiment state. \
                      This feature behind the `virtual_registry_maven` feature flag.'
                success Entities::VirtualRegistries::Packages::Maven::CachedResponse
                failure [
                  { code: 400, message: 'Bad Request' },
                  { code: 401, message: 'Unauthorized' },
                  { code: 403, message: 'Forbidden' },
                  { code: 404, message: 'Not found' }
                ]
                tags %w[maven_virtual_registries]
                is_array true
                hidden true
              end
              params do
                optional :search, type: String, desc: 'Search query', documentation: { example: 'foo/bar/mypkg' }
                use :pagination
              end
              get do
                authorize! :read_virtual_registry, registry

                not_found! if upstream&.id != params[:upstream_id]

                cached_responses = upstream.cached_responses.search_by_relative_path(declared_params[:search])

                present paginate(cached_responses), with: Entities::VirtualRegistries::Packages::Maven::CachedResponse
              end

              route_param :cached_response_id, type: Integer, desc: 'The cached response ID' do
                desc 'Delete a maven virtual registry upstream cached response' do
                  detail 'This feature was introduced in GitLab 17.4. \
                        This feature is currently in experiment state. \
                        This feature behind the `virtual_registry_maven` feature flag.'
                  success code: 204
                  failure [
                    { code: 400, message: 'Bad Request' },
                    { code: 401, message: 'Unauthorized' },
                    { code: 403, message: 'Forbidden' },
                    { code: 404, message: 'Not found' }
                  ]
                  tags %w[maven_virtual_registries]
                  hidden true
                end
                delete do
                  authorize! :destroy_virtual_registry, registry

                  not_found! if upstream&.id != params[:upstream_id]

                  destroy_conditionally!(upstream.cached_responses.find(params[:cached_response_id]))
                end
              end
            end
          end
        end
      end
    end
  end
end
