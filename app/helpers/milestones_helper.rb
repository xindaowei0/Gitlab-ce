# frozen_string_literal: true

module MilestonesHelper
  def milestone_issuable_group(issuable)
    (issuable.respond_to?(:namespace) && issuable.namespace.is_a?(Group) ? issuable.namespace : nil)
  end

  private

  def milestone_header_border(issuables)
    issuables.empty? ? 'gl-border-b-0 gl-rounded-base' : ''
  end
end
