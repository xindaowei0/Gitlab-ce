# frozen_string_literal: true

module Ci
  class TriggerPresenter < Gitlab::View::Presenter::Delegated
    presents :trigger

    def has_token_exposed?
      # TODO: ensure this change is correct.
      # we still want to display the full token for legacy triggers.
      # otherwise this requires another policy but preferably not.
      can?(current_user, :manage_trigger, trigger)
    end

    def token
      if has_token_exposed?
        trigger.token
      else
        trigger.short_token
      end
    end
  end
end
