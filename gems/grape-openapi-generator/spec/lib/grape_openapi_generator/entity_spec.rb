# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GrapeOpenapiGenerator::Generators::Entity do
  describe '#to_h' do
    context 'with a simple entity' do
      subject { described_class.new(TestEntities::SimpleUser).to_h }

      it 'generates correct OpenAPI schema structure' do
        expect(subject).to have_key(:type)
        expect(subject).to have_key(:properties)
        expect(subject).to have_key(:description)
      end

      it 'sets the correct type' do
        expect(subject[:type]).to eq('object')
      end

      it 'generates properties for all exposed fields' do
        properties = subject[:properties]
        expect(properties).to have_key(:id)
        expect(properties).to have_key(:username)
        expect(properties).to have_key(:email)
        expect(properties).to have_key(:name)
        expect(properties).to have_key(:active)
      end

      it 'uses documented types when available' do
        properties = subject[:properties]
        expect(properties[:id][:type]).to eq('integer')
        expect(properties[:username][:type]).to eq('string')
        expect(properties[:email][:type]).to eq('string')
        expect(properties[:name][:type]).to eq('string')
        expect(properties[:active][:type]).to eq('boolean')
      end

      it 'generates a human-readable description' do
        expect(subject[:description]).to eq('Simple user model')
      end
    end

    context 'with an entity containing date/time fields' do
      subject { described_class.new(TestEntities::ProjectSummary).to_h }

      it 'handles dateTime type correctly' do
        properties = subject[:properties]
        expect(properties[:created_at][:type]).to eq('dateTime')
        expect(properties[:updated_at][:type]).to eq('dateTime')
      end

      it 'generates correct description' do
        expect(subject[:description]).to eq('Project summary model')
      end
    end

    context 'with an entity containing array fields' do
      subject { described_class.new(TestEntities::GroupDetails).to_h }

      it 'handles array types correctly' do
        properties = subject[:properties]
        expect(properties[:tags][:type]).to eq('string')
      end
    end

    context 'with an entity without documentation' do
      subject { described_class.new(TestEntities::BasicEntity).to_h }

      it 'defaults to string type for undocumented fields' do
        properties = subject[:properties]
        expect(properties[:id][:type]).to eq('string')
        expect(properties[:name][:type]).to eq('string')
        expect(properties[:status][:type]).to eq('string')
      end

      it 'generates description from class name' do
        expect(subject[:description]).to eq('Basic entity model')
      end
    end

    context 'with a complex entity' do
      subject { described_class.new(TestEntities::ComplexEntity).to_h }

      it 'handles various data types' do
        properties = subject[:properties]
        expect(properties[:id][:type]).to eq('integer')
        expect(properties[:name][:type]).to eq('string')
        expect(properties[:score][:type]).to eq('number')
        expect(properties[:active][:type]).to eq('boolean')
        expect(properties[:tags][:type]).to eq('string')
        expect(properties[:metadata][:type]).to eq('hash')
        expect(properties[:created_at][:type]).to eq('dateTime')
      end
    end

    context 'with nested entities' do
      subject { described_class.new(TestEntities::ProjectWithOwner).to_h }

      it 'includes all exposed fields including nested ones' do
        properties = subject[:properties]
        expect(properties).to have_key(:id)
        expect(properties).to have_key(:name)
        expect(properties).to have_key(:owner)
        expect(properties).to have_key(:created_at)
      end

      it 'handles nested entity fields' do
        properties = subject[:properties]

        expect(properties[:owner][:type]).to eq("object")
        expect(properties[:owner][:properties]).to have_key(:id)
        expect(properties[:owner][:properties]).to have_key(:username)
        expect(properties[:owner][:properties]).to have_key(:email)
        expect(properties[:owner][:properties]).to have_key(:name)
        expect(properties[:owner][:properties]).to have_key(:active)
      end

      context 'when nested entity is defined as string' do
        subject { described_class.new(TestEntities::ProjectWithOwnerAsString).to_h }

        it 'handles nested entity fields as string' do
          properties = subject[:properties]

          expect(properties[:owner][:type]).to eq("object")
          expect(properties[:owner][:properties]).to have_key(:id)
          expect(properties[:owner][:properties]).to have_key(:username)
          expect(properties[:owner][:properties]).to have_key(:email)
          expect(properties[:owner][:properties]).to have_key(:name)
          expect(properties[:owner][:properties]).to have_key(:active)
        end
      end
    end

    context 'with conditional exposures' do
      subject { described_class.new(TestEntities::ConditionalEntity).to_h }

      it 'includes all exposed fields regardless of conditions' do
        properties = subject[:properties]
        expect(properties).to have_key(:id)
        expect(properties).to have_key(:public_name)
        expect(properties).to have_key(:private_data)
      end
    end

    context 'with computed fields' do
      subject { described_class.new(TestEntities::ComputedFieldsEntity).to_h }

      it 'includes computed fields in the schema' do
        properties = subject[:properties]
        expect(properties).to have_key(:id)
        expect(properties).to have_key(:name)
        expect(properties).to have_key(:full_name)
      end
    end
  end

  describe '#entity_properties' do
    let(:entity_generator) { described_class.new(TestEntities::SimpleUser) }

    it 'returns a hash of properties' do
      properties = entity_generator.send(:entity_properties)
      expect(properties).to be_a(Hash)
      expect(properties.keys).to include(:id, :username, :email, :name, :active)
    end
  end

  describe '#type' do
    let(:entity_generator) { described_class.new(TestEntities::SimpleUser) }

    context 'when exposure has documentation with type' do
      it 'returns the documented type' do
        exposure = double('exposure', documentation: { type: 'integer' })
        expect(entity_generator.send(:type, exposure)).to eq('integer')
      end
    end

    context 'when exposure has no documentation' do
      it 'defaults to string' do
        exposure = double('exposure', documentation: nil)
        expect(entity_generator.send(:type, exposure)).to eq('string')
      end
    end

    context 'when exposure has documentation without type' do
      it 'defaults to string' do
        exposure = double('exposure', documentation: { example: 'test' })
        expect(entity_generator.send(:type, exposure)).to eq('string')
      end
    end
  end

  describe '#description' do
    it 'generates human-readable description from class name' do
      entity_generator = described_class.new(TestEntities::SimpleUser)
      expect(entity_generator.send(:description)).to eq('Simple user model')
    end

    it 'handles nested class names' do
      entity_generator = described_class.new(TestEntities::ProjectSummary)
      expect(entity_generator.send(:description)).to eq('Project summary model')
    end

    it 'handles single word class names' do
      entity_generator = described_class.new(TestEntities::BasicEntity)
      expect(entity_generator.send(:description)).to eq('Basic entity model')
    end
  end

  describe 'integration with real-world scenarios' do
    context 'when processing entities similar to GitLab API entities' do
      it 'handles project identity-like entities' do
        result = described_class.new(TestEntities::ProjectSummary).to_h

        expect(result[:type]).to eq('object')
        expect(result[:properties]).to include(
          id: { type: 'integer' },
          name: { type: 'string' },
          description: { type: 'string' },
          path: { type: 'string' },
          created_at: { type: 'dateTime' },
          updated_at: { type: 'dateTime' },
          visibility: { type: 'string' }
        )
        expect(result[:description]).to eq('Project summary model')
      end

      it 'handles user-like entities' do
        result = described_class.new(TestEntities::SimpleUser).to_h

        expect(result[:properties]).to include(
          id: { type: 'integer' },
          username: { type: 'string' },
          email: { type: 'string' },
          name: { type: 'string' },
          active: { type: 'boolean' }
        )
      end

      it 'handles group-like entities with arrays' do
        result = described_class.new(TestEntities::GroupDetails).to_h

        expect(result[:properties]).to include(
          id: { type: 'integer' },
          name: { type: 'string' },
          path: { type: 'string' },
          web_url: { type: 'string' },
          member_count: { type: 'integer' },
          tags: { type: 'string' }
        )
      end
    end

    context 'when handling edge cases' do
      it 'gracefully handles entities with no exposures' do
        empty_entity_class = Class.new(Grape::Entity)
        result = described_class.new(empty_entity_class).to_h

        expect(result[:type]).to eq('object')
        expect(result[:properties]).to eq({})
        expect(result[:description]).to be_a(String)
      end

      it 'handles entities with complex nested structures' do
        result = described_class.new(TestEntities::ProjectWithOwner).to_h

        expect(result[:properties]).to have_key(:owner)
        expect(result[:properties][:owner]).to have_key(:type)
      end
    end
  end
end
