# frozen_string_literal: true

require 'grape-entity'


# Sample Grape::Entity classes for testing, based on real GitLab entities
module TestEntities
  # Simple entity with basic types
  class SimpleUser < Grape::Entity
    expose :id, documentation: { type: 'integer', example: 1 }
    expose :username, documentation: { type: 'string', example: 'admin' }
    expose :email, documentation: { type: 'string', example: 'john@example.com' }
    expose :name, documentation: { type: 'string', example: 'Administrator' }
    expose :active, documentation: { type: 'boolean', example: true }
  end

  # Entity with date/time fields
  class ProjectSummary < Grape::Entity
    expose :id, documentation: { type: 'integer', example: 1 }
    expose :name, documentation: { type: 'string', example: 'project1' }
    expose :description, documentation: { type: 'string', example: 'A sample project' }
    expose :path, documentation: { type: 'string', example: 'project1' }
    expose :created_at, documentation: { type: 'dateTime', example: '2020-05-07T04:27:17.016Z' }
    expose :updated_at, documentation: { type: 'dateTime', example: '2020-05-07T04:27:17.016Z' }
    expose :visibility, documentation: { type: 'string', example: 'public' }
  end

  # Entity with array fields
  class GroupDetails < Grape::Entity
    expose :id, documentation: { type: 'integer', example: 1 }
    expose :name, documentation: { type: 'string', example: 'My Group' }
    expose :path, documentation: { type: 'string', example: 'my-group' }
    expose :web_url, documentation: { type: 'string', example: 'https://gitlab.example.com/my-group' }
    expose :member_count, documentation: { type: 'integer', example: 5 }
    expose :tags, documentation: { type: 'string', is_array: true, example: ['tag1', 'tag2'] }
  end

  # Entity without documentation (should default to string)
  class BasicEntity < Grape::Entity
    expose :id
    expose :name
    expose :status
  end

  # Entity with nested entity
  class ProjectWithOwner < Grape::Entity
    expose :id, documentation: { type: 'integer', example: 1 }
    expose :name, documentation: { type: 'string', example: 'project1' }
    expose :owner, using: SimpleUser
    expose :created_at, documentation: { type: 'dateTime', example: '2020-05-07T04:27:17.016Z' }
  end

  # Entity with nested entity as String
  class ProjectWithOwnerAsString < Grape::Entity
    expose :id, documentation: { type: 'integer', example: 1 }
    expose :name, documentation: { type: 'string', example: 'project1' }
    expose :owner, using: 'TestEntities::SimpleUser'
    expose :created_at, documentation: { type: 'dateTime', example: '2020-05-07T04:27:17.016Z' }
  end

  # Entity with conditional exposures
  class ConditionalEntity < Grape::Entity
    expose :id, documentation: { type: 'integer', example: 1 }
    expose :public_name, documentation: { type: 'string', example: 'Public Name' }
    expose :private_data, documentation: { type: 'string', example: 'Secret' }, if: ->(obj, opts) { opts[:show_private] }
  end

  # Entity with computed fields
  class ComputedFieldsEntity < Grape::Entity
    expose :id, documentation: { type: 'integer', example: 1 }
    expose :name, documentation: { type: 'string', example: 'Test' }
    expose :full_name, documentation: { type: 'string', example: 'Full Test Name' } do |obj|
      "#{obj.name} (computed)"
    end
  end

  # Entity with various data types
  class ComplexEntity < Grape::Entity
    expose :id, documentation: { type: 'integer', example: 1 }
    expose :name, documentation: { type: 'string', example: 'Complex Entity' }
    expose :score, documentation: { type: 'number', example: 95.5 }
    expose :active, documentation: { type: 'boolean', example: true }
    expose :tags, documentation: { type: 'string', is_array: true, example: ['tag1', 'tag2'] }
    expose :metadata, documentation: { type: 'hash', example: { key: 'value' } }
    expose :metadata_obj, documentation: { type: 'object', example: { key: 'value' } }
    expose :created_at, documentation: { type: 'dateTime', example: '2020-05-07T04:27:17.016Z' }
  end
end
