# frozen_string_literal: true

FactoryBot.define do
  factory :catalog, class: 'CloudConnector::Catalog' do
    data { {} }
  end
end
