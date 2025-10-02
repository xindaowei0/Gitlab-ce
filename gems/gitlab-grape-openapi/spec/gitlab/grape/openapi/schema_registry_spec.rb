# frozen_string_literal: true

RSpec.describe Gitlab::Grape::Openapi::SchemaRegistry do
  let(:schema_registry) { described_class.new }

  describe '#register' do
    let(:entity_class) { Class.new(Grape::Entity) }
    let(:schema_model) { Gitlab::Grape::Openapi::Models::Schema.new }

    it 'registers a schema for an entity class' do
      schema_registry.register(entity_class, schema_model)

      expect(schema_registry.schemas[entity_class]).to eq(schema_model)
    end

    it 'does not register if the schema is not a Gitlab::Grape::Openapi::Models::Schema' do
      schema_registry.register(entity_class, 'not a schema')

      expect(schema_registry.schemas).to be_empty
    end

    it 'overwrites schemas that have already been registered' do
      schema_registry.register(entity_class, schema_model)
      schema_registry.register(entity_class, schema_model)
      expect(schema_registry.schemas[entity_class]).to eq(schema_model)
      expect(schema_registry.schemas.count).to eq(1)
    end
  end
end
