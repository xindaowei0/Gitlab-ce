# frozen_string_literal: true

RSpec.describe Gitlab::Omnibus do
  it "has a version number" do
    expect(Gitlab::Omnibus::VERSION).not_to be nil
  end

  it "does something useful" do
    expect(false).to eq(true)
  end
end
