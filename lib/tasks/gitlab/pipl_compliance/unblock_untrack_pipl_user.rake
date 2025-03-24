# frozen_string_literal: true

namespace :gitlab do
  namespace :pipl_comliance do
    desc 'activate blocked users due to pipl non compliance'
    task :unblock_untrack_pipl_user do
      user = User.find_by_id(ARGV)
      if user.nil?
        puts "User with id #{user_id} not found"
        exit 1
      end

      if user.pipl_user.nil?
        puts "User #{user.id} is not a pipl user"
        exit 1
      end

      result = ::Users::UnblockService.new(Users::Internal.admin_bot).execute(user)
      if result[:status] == :success
        puts "User #{user.id} unblocked"
      else
        puts "Error unblocking user #{user.id}: #{result[:message]}"
        exit 1
      end

      ::Users::CountryAccessLog.transaction do
        access_logs = user.country_access_logs.from_country_code(%w[CN HK MO]).with_access
        access_logs.update_all(access_count_reset_at: Time.zone.now, access_count: 0)
        ComplianceManagement::PiplUser.untrack_access!(user)
        puts "User #{user.id} untracked from pipl non compliance"
      end
    end
  end
end
