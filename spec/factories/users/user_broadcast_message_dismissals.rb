# frozen_string_literal: true

FactoryBot.define do
  factory :broadcast_message_dismissal, class: 'Users::BroadcastMessageDismissal' do
    user
    broadcast_message
  end
end
