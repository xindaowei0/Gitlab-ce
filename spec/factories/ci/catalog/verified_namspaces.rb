# frozen_string_literal: true

FactoryBot.define do
  factory :catalog_verified_namespace, class: 'Ci::Catalog::VerifiedNamespace' do
    namespace factory: :namespace
    verification_level { 0 }
  end
end
