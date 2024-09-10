class InertiaController < ApplicationController
  include Gitlab::Allowable

  include Inertia::Share

  def index # TODO: (Re)move this.
    render inertia: 'Inertia/Index', props: {
      # user: {name: "Hans"},
    }
  end
end
