# frozen_string_literal: true

module API
  module Entities
    module VirtualRegistries
      module Packages
        module Maven
          class CachedResponse < Grape::Entity
            expose :id, :group_id, :upstream_id, :upstream_checked_at, :file, :size, :downloaded_at,
              :downloads_count, :relative_path, :upstream_etag, :content_type, :created_at, :updated_at
          end
        end
      end
    end
  end
end
