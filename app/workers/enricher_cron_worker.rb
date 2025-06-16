# frozen_string_literal: true

class EnricherCronWorker # rubocop: disable Gitlab/BoundedContexts,Gitlab/NamespacedClass -- POC
  include ApplicationWorker

  idempotent!
  queue_namespace :cronjob
  data_consistency :delayed

  def perform
    nats = NATS.connect("localhost:4222")

    js = nats.jetstream
    psub = js.pull_subscribe(
      "ai_events", # subject name
      "ai_events_ruby_worker" # consumer name
    )

    # Process messages for 1 minute
    runtime_limiter = Gitlab::Metrics::RuntimeLimiter.new(1.minute)

    # Enrichment logic, at least once delivery guarantee.
    # Duplicated events may happen in case of a failure.
    loop do
      break if runtime_limiter.over_time?

      begin
        # Fetching maximum 100 messages until timeout happens
        msgs = psub.fetch(100)
        parsed_messages = msgs.map { |msg| Gitlab::Json.parse(msg.data) }
        user_ids = parsed_messages.pluck("user_id").uniq.compact # rubocop: disable CodeReuse/ActiveRecord -- POC

        # Load unique user ids
        users_by_id = User.where(id: user_ids).index_by(&:id) # rubocop: disable CodeReuse/ActiveRecord -- POC

        # Extend the payload with username
        parsed_messages.each do |data|
          username = users_by_id[data["user_id"]].try(:username)

          if username
            data["username"] = username
          else
            data["username"] = ""
            data["error"] = "missing_user"
          end

          # Publish events to the target subject one by one
          # Events from enriched_ai_events could be ingested into ClickHouse
          #
          # Possible improvement:
          # Allow two versions of the payload to be processed by the exporters:
          # - 1 event.
          # - Array of events.
          #
          # Batching multiple events into a single array reduces network overhead and improves overall throughput.
          js.publish("enriched_ai_events", Gitlab::Json.dump(data))
        end

        # Ack the original message
        msgs.each(&:ack)

      rescue NATS::IO::Timeout
        # fetch timed out, retrying
      end
    end
  end
end
