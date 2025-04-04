# frozen_string_literal: true

namespace :gitlab do
  namespace :user_management do
    desc "GitLab | User management | Update all users of a group with personal project limit to 0 and can_create_group to false"
    task :disable_project_and_group_creation, [:group_id] => :environment do |t, args|
      group = Group.find(args.group_id)
      user_ids = Member.from_union([
        group.hierarchy_members_with_inactive.select(:user_id),
        group.descendant_project_members_with_inactive.select(:user_id)
      ], remove_duplicates: false).distinct.pluck(:user_id)

      result = User.where(id: user_ids).update_all(projects_limit: 0, can_create_group: false)

      if result == user_ids.count
        puts Rainbow("Done").green
      else
        puts Rainbow("Something went wrong").red
      end
    end

    desc "GitLab | User management | Check status of user password salts on FIPS systems"
    task :fips_check_salts do
      unless Gitlab::FIPS.enabled?
        puts Rainbow('This command is only available on FIPS instances')
        exit
      end

      unmigrated_users = []

      User.active.each do |user|
        hash = user.encrypted_password
        salt_len = Devise::Pbkdf2Encryptable::Encryptors::Pbkdf2Sha512
          .split_digest(hash)[:salt].length

        unmigrated_users << user.username if salt_len < 64
      end

      msg = "Found #{unmigrated_users.length} users with unmigrated salts."

      if unmigrated_users.empty
        puts Rainbow(msg).green
      else
        msg += <<~MSG
        Salts are migrated on sign in.

        Users with unmigrated salts:
        #{unmigrated_users.join("\n")}
        MSG

        puts Rainbow(msg).red
      end
    end
  end
end
