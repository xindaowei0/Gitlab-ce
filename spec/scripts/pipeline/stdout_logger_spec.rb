# frozen_string_literal: true

require 'fast_spec_helper'
require_relative '../../../scripts/pipeline/stdout_logger'

RSpec.describe StdoutLogger, feature_category: :tooling do
  describe '.logger' do
    subject(:logger) { described_class.logger }

    it 'returns a Logger instance' do
      expect(logger).to be_a(Logger)
    end

    it 'sets the log level to INFO' do
      expect(logger.level).to eq(Logger::INFO)
    end

    it 'uses stderr as the output' do
      expect(logger.instance_variable_get(:@logdev).dev).to eq($stderr)
    end

    it 'caches the logger instance' do
      first_call = described_class.logger
      second_call = described_class.logger

      expect(first_call).to be(second_call)
    end
  end

  describe 'formatter' do
    let(:logger) { described_class.logger }
    let(:formatter) { logger.formatter }

    it 'formats ERROR messages with red color' do
      formatted = formatter.call('ERROR', nil, nil, 'Error message')

      expect(formatted).to eq("\033[0;31mError message\033[0m\n")
    end

    it 'formats INFO messages with yellow color' do
      formatted = formatter.call('INFO', nil, nil, 'Info message')

      expect(formatted).to eq("\033[0;33mInfo message\033[0m\n")
    end

    it 'formats other messages with default color' do
      formatted = formatter.call('DEBUG', nil, nil, 'Debug message')

      expect(formatted).to eq("\033[0mDebug message\033[0m\n")
    end
  end

  describe 'logging methods' do
    before do
      # Stub the logger to avoid actual logging during tests
      allow(described_class).to receive(:logger).and_return(instance_double(Logger))
    end

    describe '.error' do
      it 'delegates to logger.error' do
        expect(described_class.logger).to receive(:error).with('Error message')

        described_class.error('Error message')
      end
    end

    describe '.info' do
      it 'delegates to logger.info' do
        expect(described_class.logger).to receive(:info).with('Info message')

        described_class.info('Info message')
      end
    end

    describe '.warn' do
      it 'delegates to logger.warn' do
        expect(described_class.logger).to receive(:warn).with('Warning message')

        described_class.warn('Warning message')
      end
    end

    describe '.debug' do
      it 'delegates to logger.debug' do
        expect(described_class.logger).to receive(:debug).with('Debug message')

        described_class.debug('Debug message')
      end
    end
  end
end
