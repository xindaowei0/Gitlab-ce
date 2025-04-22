# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class BackfillDuoNanoForExistingSubscription < BatchedMigrationJob
      TODAY = Date.current
      PAID_HOSTED_PLANS = %w[bronze silver premium gold ultimate ultimate_trial ultimate_trial_paid_customer
        premium_trial opensource].freeze

      operation_name :backfill_duo_nano_for_existing_subscription
      feature_category :subscription_management

      def perform
        # Find or create the add-on once outside the batch processing
        duo_nano_add_on = GitlabSubscriptions::AddOn.find_or_create_by_name(:duo_nano)
        duo_nano_add_on_id = duo_nano_add_on.id

        # Default organization_id for fallback (consider if this is really needed)
        default_organization_id = ::Organizations::Organization.first&.id

        each_sub_batch do |sub_batch|
          # Get all eligible subscriptions in this batch
          eligible_subscriptions = sub_batch
                                     .where('end_date IS NULL OR end_date >= ?', TODAY)
                                     .joins('JOIN plans ON gitlab_subscriptions.hosted_plan_id = plans.id')
                                     .joins('JOIN namespaces ON gitlab_subscriptions.namespace_id = namespaces.id')
                                     .where('plans.name' => PAID_HOSTED_PLANS)

          # Get namespace_ids that already have the duo_nano add-on
          namespaces_to_skip = namespaces_already_have_duo_nano(eligible_subscriptions, duo_nano_add_on_id)

          # Prepare records for bulk insert
          records_to_create = prepare_records_for_bulk_insert(
            eligible_subscriptions, namespaces_to_skip, duo_nano_add_on_id, default_organization_id)

          # Bulk insert if there are records to create
          GitlabSubscriptions::AddOnPurchase.insert_all(records_to_create) if records_to_create.any?
        end
      end

      private

      def namespaces_already_have_duo_nano(eligible_subscriptions, duo_nano_add_on_id)
        GitlabSubscriptions::AddOnPurchase
          .where(subscription_add_on_id: duo_nano_add_on_id)
          .where(namespace_id: eligible_subscriptions.pluck(:namespace_id))
          .pluck(:namespace_id)
      end

      def prepare_records_for_bulk_insert(
        eligible_subscriptions, namespaces_to_skip, duo_nano_add_on_id, default_organization_id)
        records_to_create = []

        eligible_subscriptions.each do |subscription|
          next if namespaces_to_skip.include?(subscription.namespace_id)

          records_to_create << {
            subscription_add_on_id: duo_nano_add_on_id,
            namespace_id: subscription.namespace_id,
            quantity: subscription.seats,
            started_at: subscription.start_date,
            expires_on: subscription.end_date,
            purchase_xid: 'backfill existing subscription',
            trial: subscription.trial.presence || false,
            organization_id: subscription.organisation_id || default_organization_id,
            created_at: Time.current,
            updated_at: Time.current
          }
        end

        records_to_create
      end
    end
  end
end
