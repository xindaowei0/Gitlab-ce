# frozen_string_literal: true

require 'spec_helper'
require 'stringio'
require 'gitlab/housekeeper/loggable'

RSpec.describe ::Gitlab::Housekeeper::Loggable do
  include described_class

  let(:output) { StringIO.new }
  let(:logged) { output.string }

  before do
    @logger = Gitlab::Housekeeper::Logger.new(output)
  end

  describe '#puts' do
    it 'mimics Kernel#puts and logs without any tags' do
      puts
      puts :hello
      puts "world"

      expect(logged).to eq(<<~OUTPUT)

        hello
        world
      OUTPUT
    end
  end

  describe '#warn' do
    it 'mimics Kernel#warn but logs with a WARN severity' do
      warn
      warn :hello

      expect(logged).to eq("WARN: \nWARN: hello\n")
    end
  end
end
