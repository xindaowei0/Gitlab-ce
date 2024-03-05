# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'prepend security fix', feature_category: :shared do
  describe Pathname do
    describe '#join' do
      it 'logs calls to join that contain an argument starting with a /' do
        result = described_class.new('/etc/passwd')
        arguments = %w[foo /etc/passwd]

        expect(::Gitlab::AppLogger)
          .to receive(:warn)
                .with({
                  class_name: described_class.name,
                  message: PathnamePatch::PATHNAME_PATCH_LOGGER_MESSAGE,
                  arguments: arguments,
                  result: result
                })
                .and_call_original

        expect(described_class.new('/tmp').join(*arguments)).to eq(result)
      end

      it 'does not log calls to join that do not contain an argument starting with a /' do
        result = described_class.new('/tmp/etc/passwd')
        arguments = %w[etc passwd]

        expect(::Gitlab::AppLogger).not_to receive(:warn)

        expect(described_class.new('/tmp').join(*arguments)).to eq(result)
      end
    end
  end
end
