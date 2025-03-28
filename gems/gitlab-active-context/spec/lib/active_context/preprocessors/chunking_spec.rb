# frozen_string_literal: true

RSpec.describe ActiveContext::Preprocessors::Chunking do
  let(:reference_class) do
    Class.new(Test::References::Mock) do
      include ::ActiveContext::Preprocessors::Chunking

      attr_reader :content

      add_preprocessor :chunk do |refs|
        chunk(refs: refs, chunker: chunker, chunk_on: :content)
      end
    end
  end

  let(:content_1) { "Test content for reference 1" }
  let(:content_2) { "Test content for reference 2" }
  let(:reference_1) { reference_class.new(collection_id: 1, routing: 1, args: 1) }
  let(:reference_2) { reference_class.new(collection_id: 1, routing: 1, args: 1) }
  let(:references) { [reference_1, reference_2] }

  let(:mock_collection) { double(name: collection_name, partition_for: partition) }
  let(:mock_chunker) { double("Chunker") }

  let(:partition) { 2 }
  let(:collection_id) { 1 }
  let(:object_id) { 5 }
  let(:collection_name) { 'mock_collection' }

  let(:chunks_1) { [{ content: "Chunk 1.1" }, { content: "Chunk 1.2" }] }
  let(:chunks_2) { [{ content: "Chunk 2.1" }] }

  subject(:preprocess_refs) { ActiveContext::Reference.preprocess_references(references) }

  before do
    allow(reference_class).to receive(:chunker).and_return(mock_chunker)
    allow(mock_chunker).to receive(:content=)
    allow(mock_chunker).to receive(:instance_variable_set)
    allow(mock_chunker).to receive(:chunks).and_return(chunks_1, chunks_2)
    allow(ActiveContext::CollectionCache).to receive(:fetch).and_return(mock_collection)

    allow(reference_1).to receive(:content).and_return(content_1)
    allow(reference_2).to receive(:content).and_return(content_2)
  end

  context 'when processing references with a chunker' do
    it 'returns the references with documents populated' do
      result = preprocess_refs

      expect(result).to eq(references)
      expect(result[0].documents).to eq(chunks_1)
      expect(result[1].documents).to eq(chunks_2)
    end
  end

  context 'when one of the references has no content' do
    let(:content_1) { nil }

    it 'still processes the reference' do
      preprocess_refs

      expect(reference_1.documents).to eq(chunks_1)
      expect(reference_2.documents).to eq(chunks_2)
    end
  end

  context 'when the chunker raises an error' do
    let(:error) { StandardError.new('Chunking error') }

    before do
      allow(mock_chunker).to receive(:chunks).and_raise(error)
      allow(ActiveContext::ErrorHandler).to receive(:log_and_raise_error)
    end

    it 'delegates error handling to ErrorHandler' do
      expect(ActiveContext::ErrorHandler).to receive(:log_and_raise_error).with(error)

      preprocess_refs
    end
  end
end
