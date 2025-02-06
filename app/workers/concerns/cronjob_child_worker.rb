# frozen_string_literal: true

# Cronjobs that call other cronjobs should have their own queue
# namespace so that we can isolate cron activity to make end-to-end code
# mappings better.
module CronjobChildWorker # rubocop:disable Gitlab/BoundedContexts -- it's a general purpose module
  extend ActiveSupport::Concern

  included do
    queue_namespace :cronjob_child
  end
end
