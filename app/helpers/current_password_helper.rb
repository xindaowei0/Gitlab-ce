# frozen_string_literal: true

module CurrentPasswordHelper
  def current_password_required?
    !current_user.password_automatically_set? && current_user.allow_password_authentication_for_web?
  end
end
