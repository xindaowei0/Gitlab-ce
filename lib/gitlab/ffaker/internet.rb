# frozen_string_literal: true

module Gitlab
  module FFaker
    module Internet
      extend self

      def unique_username
        10_000.times do
          username = ::FFaker::Internet.unique.user_name
          return username unless User.ends_with_reserved_file_extension?(username)
        end
      end
    end
  end
end
