# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ActiveContext::Databases::Postgresql::Processor, feature_category: :global_search do
  describe '#process' do
    let(:collection) { 'items' }
    let(:simple_filter) { ActiveContext::Query.filter(status: 'active') }
    let(:simple_prefix) { ActiveContext::Query.prefix(name: 'test') }
    let(:simple_knn) do
      ActiveContext::Query.knn(
        target: 'embedding',
        vector: [0.1, 0.2],
        limit: 5
      )
    end

    context 'with filter queries' do
      it 'creates a term query for exact matches' do
        query = ActiveContext::Query.filter(status: 'active', project_id: 123)
        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM \"items\" WHERE \"status\" = 'active' AND \"project_id\" = 123")
      end

      it 'creates a terms query for array values' do
        query = ActiveContext::Query.filter(project_id: [1, 2, 3])
        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM \"items\" WHERE \"project_id\" IN (1, 2, 3)")
      end

      it 'handles mixed term and terms queries' do
        query = ActiveContext::Query.filter( status: 'active', project_id: [1, 2, 3], category: 'product')
        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM \"items\" " \
          "WHERE \"status\" = 'active' AND \"project_id\" IN (1, 2, 3) AND \"category\" = 'product'")
      end
    end

    context 'with prefix queries' do
      it 'creates a prefix query for starts-with matches' do
        query = ActiveContext::Query.prefix(name: 'test', path: 'foo/')
        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM \"items\" WHERE \"name\" LIKE 'test%' AND \"path\" LIKE 'foo/%'")
      end
    end

    context 'with AND queries' do
      it 'combines multiple filter queries with array values in must clauses' do
        filter1 = ActiveContext::Query.filter(status: %w[active pending])
        filter2 = ActiveContext::Query.filter(category: 'product')
        query = ActiveContext::Query.and(filter1, filter2)

        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM \"items\" " \
          "WHERE (\"status\" IN ('active', 'pending')) AND (\"category\" = 'product')")
      end

      it 'combines multiple filter queries in must clauses' do
        filter = ActiveContext::Query.filter(category: 'product')
        query = ActiveContext::Query.and(simple_filter, filter)

        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM \"items\" WHERE (\"status\" = 'active') AND (\"category\" = 'product')")
      end

      it 'creates a must query combining conditions' do
        query = ActiveContext::Query.and(simple_filter, simple_prefix)
        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM \"items\" WHERE (\"status\" = 'active') AND (\"name\" LIKE 'test%')")
      end
    end

    context 'with OR queries' do
      it 'handles terms queries in OR conditions' do
        filter = ActiveContext::Query.filter(project_id: [1, 2, 3])
        query = ActiveContext::Query.or(filter, simple_filter)
        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM \"items\" WHERE (\"project_id\" IN (1, 2, 3)) OR (\"status\" = 'active')")
      end

      it 'creates a should query with minimum_should_match' do
        query = ActiveContext::Query.or(simple_filter, simple_prefix)
        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM \"items\" WHERE (\"status\" = 'active') OR (\"name\" LIKE 'test%')")
      end

      context 'when containing KNN' do
        it 'returns only KNN query when no other conditions' do
          query = ActiveContext::Query.or(simple_knn)
          result = described_class.transform(collection, query)

          expect(result).to eq("SELECT * FROM \"items\" ORDER BY \"embedding\" <-> '[0.1,0.2]' LIMIT 5")
        end

        it 'combines KNN with other conditions' do
          query = ActiveContext::Query.or(simple_knn, simple_filter)
          result = described_class.transform(collection, query)

          expect(result).to eq("SELECT * FROM \"items\" " \
            "WHERE (\"status\" = 'active') ORDER BY \"embedding\" <-> '[0.1,0.2]' LIMIT 5")
        end
      end
    end

    context 'with KNN queries' do
      it 'creates a basic KNN query' do
        result = described_class.transform(collection, simple_knn)

        expect(result).to eq("SELECT * FROM \"items\" ORDER BY \"embedding\" <-> '[0.1,0.2]' LIMIT 5")
      end

      it 'applies filters in the bool query' do
        query = simple_filter.knn(
          target: 'embedding',
          vector: [0.1, 0.2],
          limit: 5
        )
        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM \"items\" " \
          "WHERE \"status\" = 'active' ORDER BY \"embedding\" <-> '[0.1,0.2]' LIMIT 5")
      end

      it 'handles terms filter' do
        filter = ActiveContext::Query.filter(project_id: [1, 2, 3])
        query = filter.knn(
          target: 'embedding',
          vector: [0.1, 0.2],
          limit: 5
        )
        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM \"items\" " \
          "WHERE \"project_id\" IN (1, 2, 3) ORDER BY \"embedding\" <-> '[0.1,0.2]' LIMIT 5")
      end

      it 'handles multiple filter conditions' do
        filter1 = ActiveContext::Query.filter(status: 'active')
        filter2 = ActiveContext::Query.filter(category: 'product')
        base_query = ActiveContext::Query.and(filter1, filter2)
        query = base_query.knn(
          target: 'embedding',
          vector: [0.1, 0.2],
          limit: 5
        )
        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM \"items\" WHERE (\"status\" = 'active') AND (\"category\" = 'product') " \
          "ORDER BY \"embedding\" <-> '[0.1,0.2]' LIMIT 5")
      end

      it 'properly handles KNN with both prefix and filter conditions' do
        filter = ActiveContext::Query.filter(status: 'active')
        prefix = ActiveContext::Query.prefix(name: 'test')
        base_query = ActiveContext::Query.and(filter, prefix)
        query = base_query.knn(
          target: 'embedding',
          vector: [0.1, 0.2],
          limit: 5
        )
        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM \"items\" WHERE (\"status\" = 'active') AND (\"name\" LIKE 'test%') " \
          "ORDER BY \"embedding\" <-> '[0.1,0.2]' LIMIT 5")
      end
    end

    context 'with limit queries' do
      it 'adds size parameter to the query' do
        query = simple_filter.limit(10)
        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM (SELECT * FROM \"items\" WHERE \"status\" = 'active') subq LIMIT 10")
      end

      it 'adds size parameter if a KNN query is used' do
        query = simple_knn.limit(10)
        result = described_class.transform(collection, query)

        expect(result).to eq("SELECT * FROM (SELECT * FROM \"items\" " \
          "ORDER BY \"embedding\" <-> '[0.1,0.2]' LIMIT 5) subq LIMIT 10")
      end
    end
  end
end
