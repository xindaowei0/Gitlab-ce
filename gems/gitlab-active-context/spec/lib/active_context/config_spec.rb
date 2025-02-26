# frozen_string_literal: true

RSpec.describe ActiveContext::Config do
  let(:logger) { ::Logger.new(nil) }
  let(:connection_model) { double('ConnectionModel') }

  before do
    described_class.configure do |config|
      config.enabled = nil
    end
  end

  describe '.configure' do
    it 'creates a new instance with the provided configuration block' do
      described_class.configure do |config|
        config.enabled = true
        config.connection_model = connection_model
        config.logger = logger
      end

      expect(described_class.enabled?).to be true
      expect(described_class.connection_model).to eq(connection_model)
      expect(described_class.logger).to eq(logger)
    end
  end

  describe '.enabled?' do
    context 'when enabled is not set' do
      it 'returns false' do
        expect(described_class.enabled?).to be false
      end
    end

    context 'when enabled is set to true' do
      before do
        described_class.configure do |config|
          config.enabled = true
        end
      end

      it 'returns true' do
        expect(described_class.enabled?).to be true
      end
    end
  end

  describe '.connection_model' do
    before do
      stub_const('Ai::ActiveContext::Connection', Class.new)
    end

    context 'when connection_model is not set' do
      it 'returns the default model' do
        expect(described_class.connection_model).to eq(::Ai::ActiveContext::Connection)
      end
    end

    context 'when connection_model is set' do
      let(:custom_model) { Class.new }

      before do
        described_class.configure do |config|
          config.connection_model = custom_model
        end
      end

      it 'returns the configured connection model' do
        expect(described_class.connection_model).to eq(custom_model)
      end
    end
  end

  describe '.collection_model' do
    before do
      stub_const('Ai::ActiveContext::Collection', Class.new)
    end

    context 'when collection_model is not set' do
      it 'returns the default model' do
        expect(described_class.collection_model).to eq(::Ai::ActiveContext::Collection)
      end
    end

    context 'when collection_model is set' do
      let(:custom_model) { Class.new }

      before do
        described_class.configure do |config|
          config.collection_model = custom_model
        end
      end

      it 'returns the configured collection model' do
        expect(described_class.collection_model).to eq(custom_model)
      end
    end
  end

  describe '.logger' do
    context 'when logger is not set' do
      it 'returns a default stdout logger' do
        expect(described_class.logger).to be_a(Logger)
      end
    end

    context 'when logger is set' do
      before do
        described_class.configure do |config|
          config.logger = logger
        end
      end

      it 'returns the configured logger' do
        expect(described_class.logger).to eq(logger)
      end
    end
  end
end
