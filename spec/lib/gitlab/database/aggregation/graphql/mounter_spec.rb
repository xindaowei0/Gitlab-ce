# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::Aggregation::Graphql::Mounter, feature_category: :database do
  let(:test_class) do
    Class.new do
      include Gitlab::Database::Aggregation::Graphql::Mounter

      attr_reader :fields

      def initialize
        @fields = []
      end

      def field(name, **options, &block)
        @fields << { name: name, options: options, block: block }
      end
    end
  end

  let(:parent_field) { test_class.new }

  describe '#mount_aggregation_engine' do
    let(:engine_class) do
      Class.new(Gitlab::Database::Aggregation::Engine)
    end

    it 'mounts the aggregation engine as a field' do
      field_options = {
        name: 'test_engine',
        description: 'Test aggregation engine'
      }
      block = proc {}
      expect(Resolvers::Analytics::Aggregation::EngineResolver)
        .to receive(:build).with(engine_class, **field_options, &block).and_return('resolver mock')
      parent_field.mount_aggregation_engine(engine_class, **field_options, &block)

      expect(parent_field.fields.size).to eq(1)
      field = parent_field.fields.first

      expect(field[:name]).to eq('testEngine')
      expect(field[:options]).to eq({
        description: 'Test aggregation engine',
        null: true,
        resolver_method: :object,
        resolver: 'resolver mock'
      })
    end
  end
end
