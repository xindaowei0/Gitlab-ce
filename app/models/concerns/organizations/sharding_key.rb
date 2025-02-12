# frozen_string_literal: true

module Organizations
  module ShardingKey
    extend ActiveSupport::Concern

    class_methods do
      def inherit_sharding_key(column, source_proc)
        unless columns_hash.key?(column.to_s)
          raise ArgumentError, format(_("Invalid sharding key column `%{column}`"), column:)
        end

        before_save do
          # rubocop:disable GitlabSecurity/PublicSend -- column is checked against columns_hash
          next if send(column).present?

          send(:"#{column}=", instance_exec(&source_proc))
          # rubocop:enable GitlabSecurity/PublicSend
        end
      end
    end
  end
end
