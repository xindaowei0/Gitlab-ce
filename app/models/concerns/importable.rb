# frozen_string_literal: true

module Importable
  extend ActiveSupport::Concern

  attr_accessor :importing
  alias importing? importing

  attr_accessor :imported
  alias imported? imported
end
