# frozen_string_literal: true

require 'fast_spec_helper'

RSpec.describe Gitlab::Utils::Telegram, feature_category: :gitlab_docs do
  let(:klass) do
    Class.new do
      include Gitlab::Utils::Telegram
    end
  end

  subject(:object) { klass.new }

  describe '#escape' do
    subject { object.escape(string) }

    let(:string) { '_my * custom ~ [markdown](string)' }

    it 'escapes markdown characters' do
      is_expected.to eq('\\_my \\* custom \\~ \\[markdown\\]\\(string\\)')
    end
  end
end
