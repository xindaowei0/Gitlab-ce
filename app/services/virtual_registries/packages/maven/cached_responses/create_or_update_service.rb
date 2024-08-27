# frozen_string_literal: true

module VirtualRegistries
  module Packages
    module Maven
      module CachedResponses
        class CreateOrUpdateService < ::BaseContainerService
          alias_method :upstream, :container

          ERRORS = {
            unauthorized: ServiceResponse.error(message: 'Unauthorized', reason: :unauthorized),
            path_not_present: ServiceResponse.error(message: 'Parameter path not present', reason: :path_not_present),
            file_not_present: ServiceResponse.error(message: 'Parameter file not present', reason: :file_not_present)
          }.freeze

          def initialize(upstream:, current_user: nil, params: {})
            super(container: upstream, current_user: current_user, params: params)
          end

          def execute
            return ERRORS[:path_not_present] unless params[:path].present?
            return ERRORS[:file_not_present] unless params[:file].present?
            return ERRORS[:unauthorized] unless allowed?

            now = Time.zone.now
            # rubocop:disable Performance/ActiveRecordSubtransactionMethods -- This service is called outside a transaction.
            # safe_find_or_create_by will create a transaction not a sub transaction.
            cr = ::VirtualRegistries::Packages::Maven::CachedResponse.safe_find_or_create_by(
              group_id: upstream.group_id,
              upstream: upstream,
              relative_path: relative_path
            )
            # rubocop:enable Performance/ActiveRecordSubtransactionMethods

            updates = {
              upstream_etag: etag,
              upstream_checked_at: now,
              file: file,
              size: file.size,
              downloaded_at: now
            }
            updates[:downloads_count] = cr.downloads_count + 1 if cr.persisted?

            cr.update!(**updates)
            ServiceResponse.success(payload: { cached_response: cr })
          end

          private

          def allowed?
            can?(current_user, :read_virtual_registry, upstream)
          end

          def file
            params[:file]
          end

          def relative_path
            "/#{params[:path]}"
          end

          def etag
            params[:etag]
          end
        end
      end
    end
  end
end
