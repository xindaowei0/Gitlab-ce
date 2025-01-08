# frozen_string_literal: true

module WorkItems
  class WorkItemCreatedEvent < Gitlab::EventStore::Event
    def schema
      {
        'type' => 'object',
        'required' => %w[id iid namespace_id],
        'properties' => {
          'id' => { 'type' => 'integer' },
          'iid' => { 'type' => 'integer' },
          'namespace_id' => { 'type' => 'integer' }
        }
      }
    end
  end
end
