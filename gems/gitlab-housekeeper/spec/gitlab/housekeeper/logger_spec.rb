# frozen_string_literal: true

require 'spec_helper'
require 'stringio'
require 'gitlab/housekeeper/loggable'

RSpec.describe ::Gitlab::Housekeeper::Logger do
  let(:output) { StringIO.new }
  let(:logged) { output.string }

  subject(:logger) { described_class.new(output) }

  describe 'formatting' do
    it 'only prints severity and message' do
      logger.info
      logger.debug 42
      logger.error RuntimeError.new('test')
      logger.warn :hello

      expect(logged).to eq(<<~OUTPUT)
        INFO: nil
        DEBUG: 42
        ERROR: test (RuntimeError)

        WARN: :hello
      OUTPUT
    end
  end
end
