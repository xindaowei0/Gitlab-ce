# frozen_string_literal: true

module Import
  module SourceUsers
    class UpdateService
      def initialize(import_source_user, params)
        @import_source_user = import_source_user
        @params = params
      end

      def execute
        result = update_placeholder_user

        if result[:status] == :error
          return ServiceResponse.error(payload: import_source_user, message: result[:message])
        end

        if update_source_user
          ServiceResponse.success(payload: import_source_user)
        else
          ServiceResponse.error(
            payload: import_source_user,
            message: import_source_user.errors.full_messages.join(', ')
          )
        end
      end

      private

      attr_reader :import_source_user, :params

      def source_name
        params[:source_name]
      end

      def source_username
        params[:source_username]
      end

      def update_placeholder_user
        user = import_source_user.placeholder_user

        return { status: :error, message: 'Import::SourceUser does not have a placeholder user' } if user.nil?

        Users::UpdateService.new(user, update_params.merge(user: user)).execute
      end

      # overridden in EE
      def update_params
        placeholder_creator = Gitlab::Import::PlaceholderUserCreator.new(
          import_type: import_source_user.import_type,
          source_name: source_name,
          source_username: source_username,
          namespace: import_source_user.namespace
        )

        update_params = {}
        update_params[:name] = placeholder_creator.placeholder_name if source_name
        update_params[:username] = placeholder_creator.placeholder_username if source_username
        update_params
      end

      def update_source_user
        import_source_user.assign_attributes({
          source_name: source_name,
          source_username: source_username
        }.compact)

        import_source_user.save
      end
    end
  end
end

Import::SourceUsers::UpdateService.prepend_mod
