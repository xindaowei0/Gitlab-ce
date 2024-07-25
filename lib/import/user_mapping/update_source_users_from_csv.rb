# frozen_string_literal: true

module Import
  module UserMapping
    class UpdateSourceUsersFromCsv < ImportCsv::BaseService
      extend ::Gitlab::Utils::Override
      include Gitlab::Utils::StrongMemoize

      REQUIRED_HEADERS = [
        'source user identifier',
        'gitlab username',
        'gitlab email'
      ].freeze

      def email_results_to_user
        # NO-OP
      end

      private

      override :attributes_for
      def attributes_for(row)
        {
          source_user_identifier: row[:source_user_identifier],
          username: row[:gitlab_username],
          email: row[:gitlab_email]
        }
      end

      def process_line(attributes)
        source_user = stored_source_users.find do |source_user|
          source_user.source_user_identifier == attributes[:source_user_identifier]
        end

        destination_user = destination_user(attributes)

        return unless source_user && destination_user

        source_user.update!(reassign_to_user: destination_user)
      end

      override :validate_headers_presence!
      def validate_headers_presence!(headers)
        # required_headers = self.class.required_headers
        #
        # headers.downcase!
        header_string = headers.dup.downcase

        return if headers && REQUIRED_HEADERS.all? { |rh| header_string.include?(rh) }

        required_headers_message = "Required headers are missing. Required headers are #{REQUIRED_HEADERS.join(', ')}"
        raise CSV::MalformedCSVError.new(required_headers_message, 1)
      end

      def stored_source_users
        import_target.import_source_users.to_a
      end
      strong_memoize_attr :stored_source_users

      def destination_user(attributes)
        search_criteria = attributes.slice(:email, :username).compact
        User.find_by(search_criteria) # rubocop:disable CodeReuse/ActiveRecord -- there's no suitable finder for this
      end
    end
  end
end
