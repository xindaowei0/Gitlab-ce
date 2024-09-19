# frozen_string_literal: true

RSpec.describe Gitlab::Backup::Cli::Output do
  describe 'logging' do
    let(:message_text) { "this is a message" }

    it 'logs info to stdout' do
      expect { described_class.info(message_text) }
        .to output(a_string_including("\u{2139}\u{FE0F} #{message_text}")).to_stdout
    end

    it 'logs success to stdout' do
      expect { described_class.success(message_text) }
        .to output(a_string_including("\u{2705}\u{FE0F} #{message_text}")).to_stdout
    end

    it 'logs warning to stderr' do
      expect { described_class.warning(message_text) }
        .to output(a_string_including("\u{26A0}\u{FE0F} #{message_text}")).to_stderr
    end

    it 'logs error to stderr' do
      expect { described_class.error(message_text) }
        .to output(a_string_including("\u{274C}\u{FE0F} #{message_text}")).to_stderr
    end

    it 'logs debug to stderr' do
      expect { described_class.debug(message_text) }
        .to output(a_string_including("\u{26Cf}\u{FE0F} #{message_text}")).to_stderr
    end
  end
end
