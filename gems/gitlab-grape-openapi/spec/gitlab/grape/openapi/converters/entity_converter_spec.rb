# frozen_string_literal: true

RSpec.describe Gitlab::Grape::Openapi::Converters::EntityConverter do
  let(:schema_registry) { Gitlab::Grape::Openapi::SchemaRegistry.new }
  let(:converter) { described_class.new(entity_class, schema_registry) }

  describe '#convert with simple objects' do
    subject(:converted_schema) { converter.convert }

    context 'exposure with no detail' do
      let(:entity_class) do
        Class.new(Grape::Entity) do
          expose :id
        end
      end

      it 'outputs properties correctly' do
        expect(subject.properties).to eq({ "id": { "type": "string" }})
      end

      it 'adds a new schema to the registry' do
        subject

        expect(converter.schema_registry.schemas.count).to eq(1)
      end
    end

    context 'exposure using entity as a string when returning a single object' do
      let(:entity_class) do
        Class.new(Grape::Entity) do
          expose :user, using: 'PersonEntity'
        end
      end

      it 'outputs properties correctly' do
        expect(subject.properties).to eq({ "user": { "$ref" => "#/components/schemas/PersonEntity" } })
      end
    end

    context 'exposure using entity as a class when returning a single object' do
      let(:entity_class) do
        Class.new(Grape::Entity) do
          expose :user, using: PersonEntity
        end
      end

      it 'outputs properties correctly' do
        expect(subject.properties).to eq({ "user": { "$ref" => "#/components/schemas/PersonEntity" } })
      end
    end

    context 'exposure using entity as a string when returning an array of objects' do
      let(:entity_class) do
        Class.new(Grape::Entity) do
          expose :users, using: 'PersonEntity', documentation: { is_array: true }
        end
      end

      it 'outputs properties correctly' do
        expect(subject.properties).to eq({"users": {
          "type": "array",
          "items": {
            "$ref" => "#/components/schemas/PersonEntity"
          }
        }})
      end
    end

    context 'exposure using entity as a class when returning an array of objects' do
      let(:entity_class) do
        Class.new(Grape::Entity) do
          expose :users, using: PersonEntity, documentation: { is_array: true }
        end
      end

      it 'outputs properties correctly' do
        expect(subject.properties).to eq({"users": {
          "type": "array",
          "items": {
            "$ref" => "#/components/schemas/PersonEntity"
          }
        }})
      end
    end

    context 'exposure with integer type and description' do
      let(:entity_class) do
        Class.new(Grape::Entity) do
          expose :id, documentation: { type: 'integer', desc: 'User ID' }
        end
      end

      it 'outputs properties correctly' do
        expect(subject.properties).to eq({ "id": { "type": "integer", "description": "User ID" }})
      end
    end

    context 'exposure with string type and email format' do
      let(:entity_class) do
        Class.new(Grape::Entity) do
          expose :email, documentation: { type: 'string', format: 'email' }
        end
      end

      it 'outputs properties correctly' do
        expect(subject.properties).to eq({ "email": { "type": "string", "format": "email" }})
      end
    end

    context 'exposure with default' do
      let(:entity_class) do
        Class.new(Grape::Entity) do
          expose :email, default: "example@gitlab.com"
        end
      end

      it 'outputs properties correctly' do
        expect(subject.properties).to eq({ "email": { "default": "example@gitlab.com", "type": "string" }})
      end
    end

    context 'exposure with example' do
      let(:entity_class) do
        Class.new(Grape::Entity) do
          expose :email, documentation: { example: 'helloworld@example.com' }
        end
      end

      it 'outputs properties correctly' do
        expect(subject.properties).to eq({ "email": { "example": "helloworld@example.com", "type": "string" }})
      end
    end
  end

  class PersonEntity < Grape::Entity
    expose :id
    expose :name
  end
end
