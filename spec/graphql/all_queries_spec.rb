# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'graphql queries', feature_category: :api do
  RSpec::Matchers.define :be_a_valid_graphql_query do
    match do |definition|
      @errors = definition.validate(GitlabSchema).second

      @errors.empty?
    end

    failure_message do
      messages = @errors.map(&:message)

      "expected query to be valid but is invalid with errors: #{messages}"
    end
  end

  Gitlab::Graphql::Queries.all.each do |definition| # rubocop:disable Rails/FindEach -- Not an ActiveRecord relation
    relative_path = definition.file.delete_prefix("#{Rails.root}/") # rubocop:disable Rails/FilePath -- Can't be used to append '/'

    describe relative_path do
      it 'is a valid query', :aggregate_failures do
        expect(definition).to be_a_valid_graphql_query
      end
    end
  end
end
