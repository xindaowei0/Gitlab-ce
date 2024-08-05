# frozen_string_literal: true

module Issues
  class CreatedEvent < Gitlab::EventStore::Event
    def schema
      {
        'type' => 'object',
        'required' => %w[
          project_id
          issue_id
        ],
        'properties' => {
          'project_id' => { 'type' => 'integer' },
          'issue_id' => { 'type' => 'integer' }
        }
      }
    end
  end
end
