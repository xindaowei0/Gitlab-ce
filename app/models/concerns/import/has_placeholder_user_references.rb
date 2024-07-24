# frozen_string_literal: true

module Import
  module HasPlaceholderUserReferences
    extend ActiveSupport::Concern

    attr_accessor :placeholder_user_references
  end
end
