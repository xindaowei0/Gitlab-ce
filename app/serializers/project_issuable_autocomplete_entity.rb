# frozen_string_literal: true

class ProjectIssuableAutocompleteEntity < Grape::Entity
  expose :iid
  expose :title
  expose :reference do |issuable|
    issuable.to_reference(full: true)
  end
  expose :icon_name, safe: true
end
