# frozen_string_literal: true

require 'grape-entity'

class AuditEventEntity < Grape::Entity
  expose :id, documentation: { type: 'integer', example: 42, description: 'Unique identifier of the audit event' }

  expose :user_id, documentation: {
    type: 'integer',
    example: 123,
    description: 'ID of the user who performed the action'
  }

  expose :action, documentation: {
    type: 'string',
    example: 'created',
    description: 'Type of action performed (created, updated, deleted, etc.)'
  }

  expose :target_type, documentation: {
    type: 'string',
    example: 'Project',
    description: 'Type of resource that was affected'
  }

  expose :target_id, documentation: {
    type: 'integer',
    example: 456,
    description: 'ID of the resource that was affected'
  }

  expose :details, documentation: {
    type: 'object',
    example: { 'previous_visibility': 'private', 'current_visibility': 'public' },
    description: 'Additional details about the event'
  }

  expose :created_at, documentation: {
    type: 'dateTime',
    example: '2023-09-15T14:30:45Z',
    description: 'When the audit event was created'
  }

  expose :ip_address, documentation: {
    type: 'string',
    example: '192.168.1.1',
    description: 'IP address from which the action was performed'
  }, if: ->(audit_event, options) { options[:admin] }

  # Computed field example
  expose :user_name, documentation: {
    type: 'string',
    example: 'john.doe',
    description: 'Username of the user who performed the action'
  } do |audit_event|
    # In a real implementation, this would fetch the username
    "user_#{audit_event.user_id}"
  end

  # Nested entity example
  expose :target_details, documentation: {
    type: 'object',
    description: 'Details about the target resource'
  }, if: ->(audit_event, options) { options[:include_target_details] } do |audit_event|
    {
      name: "Resource #{audit_event.target_id}",
      url: "/#{audit_event.target_type.downcase}s/#{audit_event.target_id}"
    }
  end
end
