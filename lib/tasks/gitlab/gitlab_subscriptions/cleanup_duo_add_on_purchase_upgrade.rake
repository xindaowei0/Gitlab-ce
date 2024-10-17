# frozen_string_literal: true

# Helps to cleanup during Duo upgrade wrongly provisioned Duo add-on purchases
# See also https://gitlab.com/gitlab-org/gitlab/-/issues/499698
#
# This rake task is only suitable for a wrongly provisioned Duo Enterprise add-on purchase,
# where the Duo Pro add-on purchase should be upgraded to Duo Enterprise.
# This task does not account for a wrongly provisioned Duo Pro add-on purchase.
# We need the cleanup to keep the previously created user add-on seat assigments.
#
# 1. Fetch Duo Enterprise add-on purchase
# 2. Fetch Duo Pro add-on purchase
# 3. Add Duo Enterprise user add-on seat assignments to Duo Pro add-on purchase
# 4. Delete Duo Enterprise add-on purchase
# 5. Upgrade Duo Pro add-on purchase to Duo Enterprise
#
# @param namespace_id - ID of namespace which needs a cleanup
#
# @example
#   bundle exec rake "gitlab:cleanup:duo_add_on_purchase_upgrade[1234]"

namespace :gitlab do
  namespace :cleanup do
    desc 'Cleanup Duo add-on purchases upgrade'
    task :duo_add_on_purchase_upgrade, [:namespace_id] => :gitlab_environment do |_t, args|
      namespace_id = args.namespace_id.presence
      raise(ArgumentError, 'Namespace_id is required') unless namespace_id

      namespace = Namespace.find(namespace_id)
      error_message = 'Namespace does not exist'
      raise(ArgumentError, error_message) unless namespace

      add_on_purchases = GitlabSubscriptions::Duo.enterprise_or_pro_for_namespace(namespace)
      add_on_purchase_count = add_on_purchases.count
      error_message = "Nothing or can not cleanup. Expected two different add-on purchases." \
        "Found #{add_on_purchase_count}."
      raise(ArgumentError, error_message) unless add_on_purchase_count == 2

      add_on_purchases_add_on_names = add_on_purchases.map(&:add_on).map(&:name).sort
      error_message = "Can not cleanup. Expected Duo Pro and Duo Enterprise add-on purchases." \
        "Found #{add_on_purchases_add_on_names.join(' and ')}"
      raise(ArgumentError, error_message) if add_on_purchases_add_on_names != %w[code_suggestions duo_enterprise]

      duo_pro_add_on_purchase = add_on_purchases.find { |a| a.add_on.code_suggestions? }
      duo_enterprise_add_on_purchase = add_on_purchases.find { |a| a.add_on.duo_enterprise? }

      duo_pro_assigned_user_ids = duo_pro_add_on_purchase.assigned_users.pluck(:user_id)
      duo_enterprise_assigned_user_ids = duo_enterprise_add_on_purchase.assigned_users.pluck(:user_id)

      user_ids_to_assign = duo_enterprise_assigned_user_ids - duo_pro_assigned_user_ids
      user_ids_to_assign_count = user_ids_to_assign.count

      if user_ids_to_assign_count > 0
        puts "Found #{user_ids_to_assign_count} seat assigments to move. User IDs: #{user_ids_to_assign}"

        user_ids_to_assign.each do |user_id_to_assign|
          duo_enterprise_add_on_purchase.assigned_users
            .find_by(user_id: user_id_to_assign)
            .update(add_on_purchase_id: duo_pro_add_on_purchase.id)

          puts "Successfully moved seat assigment for user ID #{user_id_to_assign} from Duo Enterprise to Duo Pro"
        end
      end

      puts "Successfully destroyed the Duo Enterprise add-on purchase" if duo_enterprise_add_on_purchase.destroy

      if duo_pro_add_on_purchase.update(add_on: GitlabSubscriptions::AddOn.find_by(name: "duo_enterprise"))
        puts "Successfully upgraded Duo Pro to Duo Enterprise"
      end

      puts "Cleanup finished 🎉"
    end
  end
end
