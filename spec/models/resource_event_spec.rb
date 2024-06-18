# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ResourceEvent, feature_category: :team_planning, type: :model do
  context 'when inheriting from ResourceEvent' do
    it 'must implement `synthetic_note_class` method', :aggregate_failures do
      Dir['{ee/,}app/models/**/resource*event.rb'].each do |klass|
        require(Rails.root.join(klass))
      end

      described_class.subclasses.each do |klass|
        next if klass.abstract_class?

        expect { klass.new.synthetic_note_class }
          .not_to(raise_error)
      end
    end
  end
end
