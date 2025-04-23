# frozen_string_literal: true

# rubocop:disable Gitlab/NamespacedClass -- TODO
# rubocop:disable Gitlab/BoundedContexts -- TODO
class ScheduleWithinWorker
  include ApplicationWorker
  include CronjobQueue # rubocop:disable Scalability/CronWorkerContext -- TODO

  feature_category :scalability
  data_consistency :sticky
  idempotent!

  def perform(args = {})
    worker_class = args['worker_class']&.constantize
    raise ArgumentError, "worker_class is a required argument" unless worker_class

    within_minutes = args['within_minutes'].to_i
    raise ArgumentError, "within_minutes must be greater than 1" unless within_minutes > 1

    random_minute = Random.rand(within_minutes)
    worker_class.perform_in(random_minute.minutes)

    log_hash_metadata_on_done({
      worker_class: worker_class.to_s,
      within_minutes: within_minutes,
      selected_minute: random_minute
    })
  end
end
# rubocop:enable Gitlab/BoundedContexts
# rubocop:enable Gitlab/NamespacedClass
