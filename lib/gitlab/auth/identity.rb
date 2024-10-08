# frozen_string_literal: true

module Gitlab
  module Auth
    class Identity
      include FeatureGate

      attr_reader :user, :shadow

      ##
      # Example: #<Gitlab::Auth::Identity:0x00007f8d05a82098 @user=#<User id:11 @user1>, @shadow=#<User id:12 @user2>>
      #
      def initialize(user, shadow)
        @user = user
        @shadow = shadow
      end

      ##
      # Delegate most of the methods to user
      #
      def method_missing(name, *args, **kwargs, &block)
        user.send(name, *args, **kwargs, &block)
      end

      def self.method_missing(name, *args, **kwargs, &block)
        User.send(name, *args, **kwargs, &block)
      end
    end
  end
end
