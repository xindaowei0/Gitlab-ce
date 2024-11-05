# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class Notifications < Base
        def after_create
          return unless params[:operation] == :move
          return unless target_work_item.get_widget(:notifications)

          work_item.subscriptions.each_batch(of: BATCH_SIZE) do |subscriptions_batch|
            ::Subscription.insert_all(new_work_item_subscriptions(subscriptions_batch))
          end

          work_item.sent_notifications.each_batch(of: BATCH_SIZE) do |sent_notifications_batch|
            ::SentNotification.upsert_all(
              new_work_item_sent_notifications(sent_notifications_batch), unique_by: :reply_key
            )
          end
        end

        def post_move_cleanup
          work_item.subscriptions.each_batch(of: BATCH_SIZE) do |subscriptions_batch|
            subscriptions_batch.delete_all
          end
          work_item.sent_notifications.each_batch(of: BATCH_SIZE) do |sent_notifications_batch|
            sent_notifications_batch.delete_all
          end
        end

        private

        def new_work_item_subscriptions(subscriptions_batch)
          subscriptions_batch.map do |subscription|
            new_subscription = subscription.attributes

            new_subscription.delete("id")
            new_subscription['subscribable_id'] = target_work_item.id
            new_subscription['project_id'] = target_work_item.project_id

            new_subscription
          end
        end

        def new_work_item_sent_notifications(sent_notifications_batch)
          sent_notifications_batch.map do |sent_notification|
            new_sent_notification = sent_notification.attributes

            new_sent_notification.delete("id")
            new_sent_notification['noteable_id'] = target_work_item.id
            new_sent_notification['project_id'] = target_work_item.project_id

            new_sent_notification
          end
        end
      end
    end
  end
end
