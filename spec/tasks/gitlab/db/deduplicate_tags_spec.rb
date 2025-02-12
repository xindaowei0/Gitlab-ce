# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'gitlab:db:deduplicate_tags', :silence_stdout, :reestablished_active_record_base,
  :suppress_gitlab_schemas_validate_connection, feature_category: :runner do
  pending "add some examples to (or delete) #{__FILE__}"
end
