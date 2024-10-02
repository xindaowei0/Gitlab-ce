# frozen_string_literal: true

# This service copies AwardEmoji from one Awardable to another.
#
# It expects the calling code to have performed the necessary authorization
# checks in order to allow the copy to happen.
module AwardEmojis
  class CopyService
    def initialize(from_awardable, to_awardable)
      raise ArgumentError, 'Awardables must be different' if from_awardable == to_awardable

      @from_awardable = from_awardable
      @to_awardable = to_awardable
    end

    def execute
      from_awardable.award_emoji.each_batch do |awards_batch|
        new_arwards = awards_batch.map do |award|
          new_award = award.dup.as_json
          new_award.delete("id")
          new_award['created_at'] = to_awardable.created_at
          new_award['updated_at'] = to_awardable.updated_at
          new_award['awardable_id'] = to_awardable.id
          new_award
        end

        # rubocop:disable Gitlab/BulkInsert -- speed-up clone/move and we do not want to trigger AR callbacks
        ApplicationRecord.legacy_bulk_insert(AwardEmoji.table_name, new_arwards)
        # rubocop:enable Gitlab/BulkInsert
      end

      ServiceResponse.success
    end

    private

    attr_accessor :from_awardable, :to_awardable
  end
end
