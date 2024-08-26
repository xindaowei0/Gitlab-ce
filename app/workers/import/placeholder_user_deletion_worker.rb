# frozen_string_literal: true

module Import
  class PlaceholderUserDeletionWorker
    include ApplicationWorker

    data_consistency :delayed
    idempotent!
    feature_category :importers

    def perform(user_id)
      user = User.find_by_id(user_id)
      return if user.nil?

      return if user_referenced?(user)

      user.destroy!
    end

    def user_referenced?(user)
      PlaceholderReferences::AliasResolver.models_with_columns.any? do |model, columns|
        (columns & ::Gitlab::ImportExport::Base::RelationFactory::USER_REFERENCES).any? do |user_reference_column|
          model.where(user_reference_column => user.id).any? # rubocop:disable CodeReuse/ActiveRecord -- Would need to add methods to many models
        end
      end
    end
  end
end
