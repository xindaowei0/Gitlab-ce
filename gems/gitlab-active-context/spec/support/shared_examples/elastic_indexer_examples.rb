# frozen_string_literal: true

RSpec.shared_examples 'an elastic indexer' do
  let(:logger) { instance_double(Logger, warn: nil) }
  let(:options) { {} }
  let(:ref) { double }

  before do
    allow(ActiveContext::Config).to receive(:logger).and_return(logger)
    allow(ref).to receive_messages(
      operation: :index,
      id: 1,
      partition_name: 'issues',
      identifier: '1',
      partition: 'issues_0',
      routing: 'group_1',
      serialize: 'issue 1 group_1',
      jsons: [{ title: 'Test Issue' }],
      ref_version: 123456
    )
  end

  describe '#initialize' do
    it 'initializes with empty operations and zero bulk size' do
      expect(indexer.index_operations).to be_empty
      expect(indexer.delete_operations).to be_empty
      expect(indexer.bulk_size).to eq(0)
    end
  end

  describe '#add_ref' do
    it 'adds the ref and returns true when bulk threshold is reached' do
      allow(indexer).to receive(:bulk_threshold).and_return(1)
      expect(indexer.add_ref(ref)).to be true
      expect(indexer.index_operations).not_to be_empty
    end

    it 'adds the ref and returns false when bulk threshold is not reached' do
      allow(indexer).to receive(:bulk_threshold).and_return(1000000)
      expect(indexer.add_ref(ref)).to be false
      expect(indexer.index_operations).not_to be_empty
    end

    it 'raises an error for unsupported operations' do
      allow(ref).to receive(:operation).and_return(:unsupported)
      expect { indexer.add_ref(ref) }.to raise_error(StandardError, /Operation unsupported is not supported/)
    end
  end

  describe '#empty?' do
    it 'returns true when there are no operations' do
      expect(indexer).to be_empty
    end

    it 'returns false when there are operations' do
      indexer.instance_variable_set(:@index_operations, [{}])
      expect(indexer).not_to be_empty
    end
  end

  describe '#bulk' do
    context 'when only index operations are present' do
      before do
        indexer.instance_variable_set(:@index_operations, [{ index: {} }])
        indexer.instance_variable_set(:@delete_operations, [])
      end

      it 'calls bulk on the client with flattened operations' do
        expect(client).to receive(:bulk).with(body: [{ index: {} }], refresh: true)
        indexer.bulk
      end
    end

    context 'when delete operations are present' do
      let(:delete_op) do
        {
          index: 'issues_0',
          body: {
            query: {
              bool: {
                filter: [
                  { term: { ref_id: '1' } }
                ]
              }
            }
          }
        }
      end

      before do
        indexer.instance_variable_set(:@index_operations, [])
        indexer.instance_variable_set(:@delete_operations, [delete_op])
      end

      it 'calls delete_by_query on the client with the correct parameters' do
        expect(client).to receive(:delete_by_query).with(
          index: 'issues_0',
          body: {
            query: {
              bool: {
                filter: [
                  { term: { ref_id: '1' } }
                ]
              }
            }
          }
        )
        indexer.bulk
      end
    end

    context 'when both index and delete operations are present' do
      let(:delete_op) do
        {
          index: 'issues_0',
          body: {
            query: {
              bool: {
                filter: [
                  { term: { ref_id: '1' } }
                ]
              }
            }
          }
        }
      end

      before do
        indexer.instance_variable_set(:@index_operations, [{ index: {} }])
        indexer.instance_variable_set(:@delete_operations, [delete_op])
      end

      it 'calls both bulk and delete_by_query on the client' do
        expect(client).to receive(:bulk).with(body: [{ index: {} }], refresh: true)
        expect(client).to receive(:delete_by_query).with(
          index: 'issues_0',
          body: {
            query: {
              bool: {
                filter: [
                  { term: { ref_id: '1' } }
                ]
              }
            }
          }
        )
        indexer.bulk
      end
    end
  end

  describe '#process_bulk_errors' do
    before do
      indexer.instance_variable_set(:@refs, [ref])
    end

    context 'when there are no errors' do
      it 'returns an empty array' do
        result = [{ 'errors' => false }]
        expect(indexer.process_bulk_errors(result)).to be_empty
      end
    end

    context 'when there are errors' do
      let(:result) do
        [{
          'errors' => true,
          'items' => [
            { 'index' => { '_id' => '1:0', 'error' => 'Error message', 'status' => 400 } }
          ]
        }]
      end

      it 'logs warnings and returns failed refs' do
        # Allow extract_identifier to receive missing or nil _id
        allow(indexer).to receive(:extract_identifier).with(nil).and_return(nil)
        allow(indexer).to receive(:extract_identifier).with('1:0').and_return('1')

        expect(logger).to receive(:warn).with(
          'message' => 'indexing_failed',
          'meta.indexing.error' => 'Error message',
          'meta.indexing.status' => 400,
          'meta.indexing.operation_type' => 'index',
          'meta.indexing.ref' => 'issue 1 group_1',
          'meta.indexing.identifier' => '1'
        )

        failed_refs = indexer.process_bulk_errors(result)
        expect(failed_refs).to eq([ref])
      end
    end
  end

  describe '#reset' do
    before do
      indexer.instance_variable_set(:@index_operations, [{}])
      indexer.instance_variable_set(:@delete_operations, [{}])
      indexer.instance_variable_set(:@bulk_size, 100)
    end

    it 'resets operations and bulk size' do
      indexer.reset
      expect(indexer.index_operations).to be_empty
      expect(indexer.delete_operations).to be_empty
      expect(indexer.bulk_size).to eq(0)
    end
  end

  describe '#delete_query' do
    it 'creates a basic query without ref_version when not specified' do
      query = indexer.send(:delete_query, ref: ref)
      expect(query).to eq({
        query: {
          bool: {
            filter: [
              {
                term: {
                  ref_id: '1'
                }
              }
            ]
          }
        }
      })
    end

    it 'adds must_not clause with ref_version when specified' do
      query = indexer.send(:delete_query, ref: ref, ref_version: true)
      expect(query).to eq({
        query: {
          bool: {
            filter: [
              {
                term: {
                  ref_id: '1'
                }
              }
            ],
            must_not: [
              {
                term: {
                  ref_version: {
                    value: 123456
                  }
                }
              }
            ]
          }
        }
      })
    end
  end

  describe '#build_operations' do
    context 'when operation is :index or :upsert' do
      before do
        allow(ref).to receive(:operation).and_return(:index)
      end

      it 'adds both index and delete operations' do
        expect(indexer).to receive(:add_operation).with(
          type: :index,
          op: [
            { update: { _index: 'issues_0', _id: '1:0', routing: 'group_1' } },
            { doc: { title: 'Test Issue' }, doc_as_upsert: true }
          ]
        )

        expect(indexer).to receive(:add_operation).with(
          type: :delete,
          op: {
            index: 'issues_0',
            body: {
              query: {
                bool: {
                  filter: [
                    { term: { ref_id: '1' } }
                  ],
                  must_not: [
                    { term: { ref_version: { value: 123456 } } }
                  ]
                }
              }
            }
          }
        )

        indexer.send(:build_operations, ref)
      end
    end

    context 'when operation is :delete' do
      before do
        allow(ref).to receive(:operation).and_return(:delete)
      end

      it 'adds only delete operation' do
        expect(indexer).to receive(:add_operation).with(
          type: :delete,
          op: {
            index: 'issues_0',
            body: {
              query: {
                bool: {
                  filter: [
                    { term: { ref_id: '1' } }
                  ]
                }
              }
            }
          }
        )

        # Should not call add_operation with type: :index
        expect(indexer).not_to receive(:add_operation).with(type: :index, op: anything)

        indexer.send(:build_operations, ref)
      end
    end
  end
end
