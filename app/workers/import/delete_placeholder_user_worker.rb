# frozen_string_literal: true

module Import
  class DeletePlaceholderUserWorker
    include ApplicationWorker

    data_consistency :delayed
    idempotent!
    feature_category :importers

    def perform(placeholder_user_id)
      return if placeholder_user_id.nil?

      placeholder_user = User.find_by_id(placeholder_user_id)
      return if placeholder_user.nil? || !placeholder_user.placeholder?

      if placeholder_user_referenced?(placeholder_user_id)
        log_placeholder_user_not_deleted(placeholder_user_id)
        return
      end

      placeholder_user.delete_async(
        deleted_by: placeholder_user,
        params: { "skip_authorization" => true }
      )
    end

    private

    def log_placeholder_user_not_deleted(placeholder_user_id)
      ::Import::Framework::Logger.warn(
        message: 'Unable to delete placeholder user because it is still referenced in other tables',
        placeholder_user_id: placeholder_user_id
      )
    end

    def placeholder_user_referenced?(placeholder_user_id)
      PlaceholderReferences::AliasResolver.models_with_data.any? do |model, data|
        columns = data[:columns].values - data[:columns_ignored_on_deletion].to_a
        (columns & ::Gitlab::ImportExport::Base::RelationFactory::USER_REFERENCES).any? do |user_reference_column|
          model.where(user_reference_column => placeholder_user_id).any? # rubocop:disable CodeReuse/ActiveRecord -- Adding a scope for all possible models would not be feasible here
        end
      end
    end
  end
end
