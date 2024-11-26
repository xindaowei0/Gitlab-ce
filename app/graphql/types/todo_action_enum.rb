# frozen_string_literal: true

module Types
  class TodoActionEnum < BaseEnum
    TodoPresenter.action_types.each do |action_type|
      value action_type[:value], value: action_type[:id], description: action_type[:description]
    end
  end
end
