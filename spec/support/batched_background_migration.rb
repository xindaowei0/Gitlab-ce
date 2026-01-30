# frozen_string_literal: true

RSpec.configure do |config|
  config.before(:context, :background_migration) do
    migrate_down_on_each_database_if_finalized!
  end
end
