# frozen_string_literal: true

class UnlocksController < Devise::UnlocksController # rubocop:disable Gitlab/NamespacedClass -- Devise controllers exempt
  feature_category :system_access

  # overridden from Devise
  # https://github.com/heartcombo/devise/blob/95618806c4c27de38296dd84bfa73bfe2b27bffe/app/controllers/devise/unlocks_controller.rb
  # GET /resource/unlock?unlock_token=abcdef
  # GET /o/:organization_path/resource/unlock?unlock_token=abcdef
  def show
    self.resource = unlock_by_access_token
    yield resource if block_given?

    if resource.errors.empty?
      set_flash_message! :notice, :unlocked
      respond_with_navigational(resource) { redirect_to after_unlock_path_for(resource) }
    else
      respond_with_navigational(resource.errors, status: :unprocessable_entity) { render :new }
    end
  end

  private

  # extracted from Lockable class methods and modified to use Organization in query
  # https://github.com/heartcombo/devise/blob/95618806c4c27de38296dd84bfa73bfe2b27bffe/lib/devise/models/lockable.rb#L189
  def unlock_by_access_token
    permitted = params.permit(:unlock_token)
    original_token = permitted[:unlock_token]
    unlock_token   = Devise.token_generator.digest(resource_class, :unlock_token,
      permitted[:unlock_token])

    lockable = resource_class.find_or_initialize_with_errors(
      [:organization_id, :unlock_token],
      { organization_id: ::Current.organization.id, unlock_token: unlock_token }
    )
    lockable.unlock_access! if lockable.persisted?
    lockable.unlock_token = original_token
    lockable
  end
end
