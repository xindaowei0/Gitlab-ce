require_relative '../../fixtures/entities/audit_event'

module Endpoints
  class AuditEvents < Grape::API
    version 'v1', using: :path
    format :json
    prefix :api

    resource :audit_events do
      desc 'Get a list of audit events' do
        success AuditEventEntity
        is_array true
      end
      params do
        optional :user_id, type: Integer, desc: 'Filter by user ID'
        optional :action, type: String, desc: 'Filter by action type'
        optional :page, type: Integer, default: 1, desc: 'Page number'
        optional :per_page, type: Integer, default: 20, desc: 'Number of items per page'
      end
      get do

      end
    end
  end
end
