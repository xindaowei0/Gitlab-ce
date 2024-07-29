# frozen_string_literal: true

require 'rubocop_spec_helper'
require_relative '../../../rubocop/cop/struct_new_keyword_init'

RSpec.describe RuboCop::Cop::StructNewKeywordInit do
  it 'flags a struct without keyword_init' do
    expect_offense(<<~CODE)
      Struct.new(:name)
      ^^^^^^^^^^^^^^^^^ Set `keyword_init: true` here for best compatibility. [...]
    CODE
  end

  it 'flags a struct with keyword_init: false' do
    expect_offense(<<~CODE)
      Struct.new(:name, keyword_init: false)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Set `keyword_init: true` here for best compatibility. [...]
    CODE
  end

  it 'does not flag a struct with keyword_init: true' do
    expect_no_offenses('Struct.new(:name, keyword_init: true)')
  end
end
