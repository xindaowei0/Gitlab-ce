# frozen_string_literal: true

# Replace the deprecated ActiveRecord::Migration.check_pending! method with
# ActiveRecord::Migration.check_all_pending!
#
# It's required for health_check gem to work properly until the following PR is merged:
# https://github.com/Purple-Devs/health_check/pull/148
module ActiveRecord
  module GitlabPatches
    module Migration
      extend ActiveSupport::Concern

      class_methods do
        def check_pending!
          check_all_pending!
        end
      end
    end
  end
end

ActiveSupport.on_load(:active_record) do
  ActiveRecord::Migration.prepend(ActiveRecord::GitlabPatches::Migration)
end
