# frozen_string_literal: true

FactoryBot.define do
  factory :anti_abuse_trust_and_safety_report, class: 'AntiAbuse::TrustAndSafetyReport' do
    upload

    nsfw_flagged { false }
    score_neutral { 0.90 }
    score_drawings { 0.03 }
    score_hentai { 0.02 }
    score_porn { 0.03 }
    score_sexy { 0.02 }

    trait :flagged do
      nsfw_flagged { true }
      score_neutral { 0.10 }
      score_drawings { 0.05 }
      score_hentai { 0.10 }
      score_porn { 0.60 }
      score_sexy { 0.15 }
    end

    trait :with_error do
      nsfw_flagged { false }
      scan_error { 'Failed to process image' }
      score_neutral { nil }
      score_drawings { nil }
      score_hentai { nil }
      score_porn { nil }
      score_sexy { nil }
    end
  end
end
