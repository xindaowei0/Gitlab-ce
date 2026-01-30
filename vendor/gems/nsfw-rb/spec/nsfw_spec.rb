# frozen_string_literal: true

require 'spec_helper'

RSpec.describe NSFW do
  it 'has a version number' do
    expect(NSFW::VERSION).not_to be_nil
    expect(NSFW::VERSION).to eq('0.2.0')
  end
end
