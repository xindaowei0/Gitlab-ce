# frozen_string_literal: true

class GraphqlExplorerController < BaseActionController # rubocop:disable Gitlab/NamespacedClass -- This is a shared controller used globally
  include Gitlab::GonHelper

  def show
    add_gon_variables
  end
end
