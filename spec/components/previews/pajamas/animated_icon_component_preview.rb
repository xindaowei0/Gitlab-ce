# frozen_string_literal: true

module Pajamas
  class AnimatedIconComponentPreview < ViewComponent::Preview
    # @param icon select {{ Pajamas::AnimatedIconComponent::ICONS }}
    # @param variant select {{ Pajamas::AnimatedIconComponent::VARIANT_CLASSES.keys }}
    # @param is_on toggle
    def default(icon: :chevron_down_up, variant: :opened, is_on: false)
      render(Pajamas::AnimatedIconComponent.new(
        icon: icon.to_sym,
        variant: variant.to_sym,
        is_on: is_on
      ))
    end
  end
end
