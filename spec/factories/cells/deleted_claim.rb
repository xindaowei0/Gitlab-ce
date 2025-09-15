# frozen_string_literal: true

FactoryBot.define do
  factory :cells_deleted_claim, class: 'Cells::DeletedClaim' do
    deleted_row_identifier { rand(1..1000) }
    source_table { %w[users gpg_key_subkeys].sample }
    deleted_row_data { {} }
  end
end
