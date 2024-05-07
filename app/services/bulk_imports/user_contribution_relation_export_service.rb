# frozen_string_literal: true

module BulkImports
  class UserContributionRelationExportService
    def initialize(user_id, portable, jid)
      @user = User.find(user_id)
      @portable = portable
      @jid = jid
    end

    def execute
      # Set up query to get cached users and set it as user_contributions on the portable model
      @portable.user_contributions = user_contributions_export_mapper.get_contributing_users
      relation = BulkImports::FileTransfer::BaseConfig::USER_CONTRIBUTIONS_RELATION

      RelationExportService.new(@user, @portable, relation, @jid).execute

      user_contributions_export_mapper.clear_cache
    end

    private

    attr_reader :portable

    def user_contributions_export_mapper
      @contributions_mapper ||= UserContributionsExportMapper.new(portable)
    end
  end
end
