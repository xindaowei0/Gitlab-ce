# frozen_string_literal: true

require 'spec_helper'

RSpec.describe PersonalAccessTokens::ExpiringPersonalTokenWorker, type: :worker, feature_category: :system_access do
  subject(:worker) { described_class.new }

  describe '#perform' do
    context 'when a token needs to be notified' do
      let_it_be(:user) { create(:user) }
      let_it_be(:expiring_token) do
        create(:personal_access_token, name: 'expiring_token', user: user, expires_at: 5.days.from_now)
      end

      let_it_be(:expiring_token2) do
        create(:personal_access_token, name: 'expiring_token2', user: user, expires_at: 3.days.from_now)
      end

      let_it_be(:thirty_days_expiring_token) do
        create(:personal_access_token, name: 'thirty_days_expiring_token', user: user, expires_at: 28.days.from_now)
      end

      let_it_be(:sixty_days_expiring_token) do
        create(:personal_access_token, name: 'sixty_days_expiring_token', user: user, expires_at: 58.days.from_now)
      end

      let_it_be(:notified_token) do
        create(:personal_access_token, name: 'notified_token', user: user, expires_at: 5.days.from_now,
          expire_notification_delivered: true)
      end

      let_it_be(:seven_days_notified_token) do
        create(:personal_access_token, name: 'seven_days_notified_token', user: user, expires_at: 5.days.from_now,
          seven_days_notification_sent_at: Time.current)
      end

      let_it_be(:not_expiring_token) do
        create(:personal_access_token, name: 'not_expiring_token', user: user, expires_at: 10.months.from_now)
      end

      let_it_be(:impersonation_token) do
        create(:personal_access_token, name: 'impersonation_token', user: user, expires_at: 5.days.from_now,
          impersonation: true)
      end

      it 'uses notification service to send emails for each interval' do
        expect_next_instance_of(NotificationService) do |notification_service|
          expect(notification_service).to receive(:access_token_about_to_expire).with(user,
            match_array([expiring_token.name, expiring_token2.name]), a_hash_including(days_to_expire: 7))
          expect(notification_service).to receive(:access_token_about_to_expire).with(user,
            match_array([thirty_days_expiring_token.name]), a_hash_including(days_to_expire: 30))
          expect(notification_service).to receive(:access_token_about_to_expire).with(user,
            match_array([sixty_days_expiring_token.name]), a_hash_including(days_to_expire: 60))
        end

        worker.perform
      end

      it 'marks expiring_token as delivered', :freeze_time do
        expect(expiring_token.expire_notification_delivered).to eq(false)
        expect(expiring_token.seven_days_notification_sent_at).to be_nil
        expect(expiring_token.thirty_days_notification_sent_at).to be_nil
        expect(expiring_token.sixty_days_notification_sent_at).to be_nil

        worker.perform

        expiring_token.reload
        expect(expiring_token.expire_notification_delivered).to eq(true)
        expect(expiring_token.seven_days_notification_sent_at).to eq(Time.current)
        expect(expiring_token.thirty_days_notification_sent_at).to be_nil
        expect(expiring_token.sixty_days_notification_sent_at).to be_nil
      end

      it 'marks thirty_days_expiring_token as delivered', :freeze_time do
        expect(thirty_days_expiring_token.expire_notification_delivered).to eq(false)
        expect(thirty_days_expiring_token.seven_days_notification_sent_at).to be_nil
        expect(thirty_days_expiring_token.thirty_days_notification_sent_at).to be_nil
        expect(thirty_days_expiring_token.sixty_days_notification_sent_at).to be_nil

        worker.perform

        thirty_days_expiring_token.reload
        expect(thirty_days_expiring_token.expire_notification_delivered).to eq(false)
        expect(thirty_days_expiring_token.seven_days_notification_sent_at).to be_nil
        expect(thirty_days_expiring_token.thirty_days_notification_sent_at).to eq(Time.current)
        expect(thirty_days_expiring_token.sixty_days_notification_sent_at).to be_nil
      end

      it 'marks sixty_days_expiring_token as delivered', :freeze_time do
        expect(sixty_days_expiring_token.expire_notification_delivered).to eq(false)
        expect(sixty_days_expiring_token.seven_days_notification_sent_at).to be_nil
        expect(sixty_days_expiring_token.thirty_days_notification_sent_at).to be_nil
        expect(sixty_days_expiring_token.sixty_days_notification_sent_at).to be_nil

        worker.perform

        sixty_days_expiring_token.reload
        expect(sixty_days_expiring_token.expire_notification_delivered).to eq(false)
        expect(sixty_days_expiring_token.seven_days_notification_sent_at).to be_nil
        expect(sixty_days_expiring_token.thirty_days_notification_sent_at).to be_nil
        expect(sixty_days_expiring_token.sixty_days_notification_sent_at).to eq(Time.current)
      end

      it 'does not mark not_expiring_token as delivered' do
        expect(not_expiring_token.expire_notification_delivered).to eq(false)
        expect(not_expiring_token.seven_days_notification_sent_at).to be_nil
        expect(not_expiring_token.thirty_days_notification_sent_at).to be_nil
        expect(not_expiring_token.sixty_days_notification_sent_at).to be_nil

        worker.perform

        not_expiring_token.reload
        expect(not_expiring_token.expire_notification_delivered).to eq(false)
        expect(not_expiring_token.seven_days_notification_sent_at).to be_nil
        expect(not_expiring_token.thirty_days_notification_sent_at).to be_nil
        expect(not_expiring_token.sixty_days_notification_sent_at).to be_nil
      end

      context 'when expiring_pats_30d_60d_notifications feature is disabled' do
        before do
          stub_feature_flags(expiring_pats_30d_60d_notifications: false)
        end

        it 'does not mark the notification as delivered' do
          expect(NotificationService).not_to receive(:new)
          expect { worker.perform }.not_to change { expiring_token.reload.seven_days_notification_sent_at }
        end
      end

      it 'avoids N+1 queries', :use_sql_query_cache do
        control = ActiveRecord::QueryRecorder.new(skip_cached: false) { worker.perform }

        user1 = create(:user)
        create(:personal_access_token, user: user1, expires_at: 5.days.from_now)

        user2 = create(:user)
        create(:personal_access_token, user: user2, expires_at: 5.days.from_now)

        # Query count increased for the user look up
        # there are still two N+1 queries one for token name look up and another for token update.
        expect { worker.perform }.not_to exceed_all_query_limit(control).with_threshold(2)
      end
    end

    context 'when no tokens need to be notified' do
      let_it_be(:pat) do
        create(:personal_access_token, expires_at: 5.days.from_now, expire_notification_delivered: true)
      end

      let_it_be(:seven_days_pat) do
        create(:personal_access_token, expires_at: 5.days.from_now,
          seven_days_notification_sent_at: Time.current - 2.days)
      end

      it "doesn't call notification services" do
        expect(worker).not_to receive(:notification_service)

        worker.perform
      end

      it "doesn't change the notification delivered of the token" do
        expect { worker.perform }.not_to change { pat.reload.expire_notification_delivered }
      end
    end

    context 'when a token is an impersonation token' do
      let_it_be(:pat) { create(:personal_access_token, :impersonation, expires_at: 5.days.from_now) }

      it "doesn't use notification service to send the email" do
        expect(worker).not_to receive(:notification_service)

        worker.perform
      end

      it "doesn't change the notification delivered of the token" do
        expect { worker.perform }.not_to change { pat.reload.expire_notification_delivered }
      end
    end
  end
end
