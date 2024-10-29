# frozen_string_literal: true

module QA
  module Flow
    module Login
      extend self

      def while_signed_in(as:, address: :gitlab)
        sign_in(as: as, address: address)

        result = yield

        Page::Main::Menu.perform(&:sign_out)
        result
      end

      def while_signed_in_as_admin(address: :gitlab, &block)
        while_signed_in(as: Runtime::UserStore.admin_user, address: address, &block)
      end

      def sign_in(as:, address: :gitlab, skip_page_validation: false)
        Page::Main::Login.perform do |login|
          login.redirect_to_login_page(address)

          login.sign_in_using_credentials(user: as, skip_page_validation: skip_page_validation)
        end
      end

      def sign_in_as_admin(address: :gitlab)
        sign_in(as: Runtime::UserStore.admin_user, address: address, admin: true)
      end

      def sign_in_unless_signed_in(user:, address: :gitlab)
        sign_in(as: user, address: address) unless Page::Main::Menu.perform do |menu|
          menu.signed_in_as_user?(user)
        end
      end
    end
  end
end

QA::Flow::Login.prepend_mod_with('Flow::Login', namespace: QA)
