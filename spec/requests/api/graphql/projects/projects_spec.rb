# frozen_string_literal: true

require 'spec_helper'
require_relative './shared_spec'

RSpec.describe 'getting a collection of projects', feature_category: :source_code_management do
  it_behaves_like 'getting a collection of projects'
end
