# frozen_string_literal: true

require 'spec_helper'

RSpec.describe PersonalAccessTokens::ExpiringBotTokenWorker, type: :worker, feature_category: :system_access do
  subject(:worker) { described_class.new }

  shared_examples 'sends notification about expiry of bot user tokens' do
    it 'uses notification service to send the email' do
      expect_next_instance_of(NotificationService) do |notification_service|
        expect(notification_service).to receive(:bot_resource_access_token_about_to_expire)
                                          .with(project_bot,
                                            expiring_token.name,
                                            a_hash_including(days_to_expire: 7))

        expect(notification_service).to receive(:bot_resource_access_token_about_to_expire)
                                          .with(project_bot,
                                            thirty_days_expiring_token.name,
                                            a_hash_including(days_to_expire: 30))

        expect(notification_service).to receive(:bot_resource_access_token_about_to_expire)
                                          .with(project_bot,
                                            sixty_days_expiring_token.name,
                                            a_hash_including(days_to_expire: 60))
      end

      worker.perform
    end

    it 'marks expiring_token as delivered', :freeze_time do
      expiring_token.reload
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

    it 'does not mark not_expiring_token as delivered', :freeze_time do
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

    it 'marks the notification as delivered', :freeze_time do
      expect { worker.perform }.to change { expiring_token.reload.expire_notification_delivered }.from(false).to(true)
        .and change { expiring_token.reload.seven_days_notification_sent_at }.from(nil).to(Time.current)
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
  end

  describe '#perform' do
    context 'when a token is owned by a project bot' do
      let_it_be(:project_bot) { create(:user, :project_bot) }
      let_it_be(:project) { create(:project, developers: project_bot) }
      let_it_be(:expiring_token) do
        create(:personal_access_token, name: 'expiring_token', user: project_bot, expires_at: 5.days.from_now)
      end

      let_it_be(:thirty_days_expiring_token) do
        create(:personal_access_token, name: 'thirty_days_expiring_token', user: project_bot,
          expires_at: 28.days.from_now)
      end

      let_it_be(:sixty_days_expiring_token) do
        create(:personal_access_token, name: 'sixty_days_expiring_token', user: project_bot,
          expires_at: 58.days.from_now)
      end

      let_it_be(:not_expiring_token) do
        create(:personal_access_token, name: 'not_expiring_token', user: project_bot, expires_at: 11.months.from_now)
      end

      let(:fake_wh_service) { double }

      it_behaves_like 'sends notification about expiry of bot user tokens'

      context 'with a project webhook' do
        let_it_be(:project_hook) { create(:project_hook, project: project, resource_access_token_events: true) }

        let(:hook_data) { {} }

        it 'executes access token webhook' do
          expect(Gitlab::DataBuilder::ResourceAccessToken).to receive(:build).with(expiring_token, :expiring,
            project).and_return(hook_data)
          expect(fake_wh_service).to receive(:async_execute).once

          expect(WebHookService)
            .to receive(:new)
            .with(
              project_hook,
              {},
              'resource_access_token_hooks',
              idempotency_key: anything
            ) { fake_wh_service }

          worker.perform
        end
      end

      it 'avoids N+1 queries', :use_sql_query_cache do
        control = ActiveRecord::QueryRecorder.new(skip_cached: false) { worker.perform }

        user1 = create(:user, :project_bot, developer_of: project)
        create(:personal_access_token, user: user1, expires_at: 5.days.from_now)

        user2 = create(:user, :project_bot, developer_of: project)
        create(:personal_access_token, user: user2, expires_at: 5.days.from_now)

        expect { worker.perform }.not_to exceed_all_query_limit(control)
      end
    end

    context 'when a token is owned by a group bot' do
      let_it_be(:project_bot) { create(:user, :project_bot) }
      let_it_be(:expiring_token) do
        create(:personal_access_token, name: 'expiring_token', user: project_bot, expires_at: 5.days.from_now)
      end

      let_it_be(:thirty_days_expiring_token) do
        create(:personal_access_token, name: 'thirty_days_expiring_token', user: project_bot,
          expires_at: 28.days.from_now)
      end

      let_it_be(:sixty_days_expiring_token) do
        create(:personal_access_token, name: 'sixty_days_expiring_token', user: project_bot,
          expires_at: 58.days.from_now)
      end

      let_it_be(:not_expiring_token) do
        create(:personal_access_token, name: 'not_expiring_token', user: project_bot, expires_at: 11.months.from_now)
      end

      context 'when the group of the resource bot exists' do
        let_it_be(:group) { create(:group) }

        before_all do
          group.add_maintainer(project_bot)
        end

        it_behaves_like 'sends notification about expiry of bot user tokens'
      end

      context 'when the group of the resource bot has been deleted' do
        it 'does not update token with no delivery' do
          expect(Group).to be_none
          expect(Project).to be_none

          expect { worker.perform }.not_to change { expiring_token.reload.seven_days_notification_sent_at }
        end
      end
    end

    context 'when exception is raised during processing' do
      let_it_be(:group) { create(:group) }
      let_it_be(:project_bot) { create(:user, :project_bot) }
      let_it_be(:expiring_token) do
        create(:personal_access_token, name: 'expiring_token', user: project_bot, expires_at: 5.days.from_now)
      end

      before_all do
        group.add_maintainer(project_bot)
      end

      context 'with a single resource access token' do
        before do
          allow_next_instance_of(NotificationService) do |service|
            allow(service).to(
              receive(:bot_resource_access_token_about_to_expire)
                .with(project_bot, expiring_token.name, a_hash_including(days_to_expire: 7))
                .and_raise('boom!')
            )
          end
        end

        it 'logs error' do
          expect(Gitlab::AppLogger).to(
            receive(:error)
              .with({ message: 'Failed to send notification about expiring resource access tokens',
                      class: described_class,
                      "exception.class": "RuntimeError",
                      "exception.message": "boom!",
                      user_id: project_bot.id })
          )

          worker.perform
        end

        it 'does not update token with failed delivery' do
          expect { worker.perform }.not_to change { expiring_token.reload.seven_days_notification_sent_at }
        end
      end

      context 'with multiple resource access tokens' do
        let_it_be(:another_project_bot) { create(:user, :project_bot) }
        let_it_be(:another_expiring_token) do
          create(:personal_access_token, user: another_project_bot, expires_at: 5.days.from_now)
        end

        before_all do
          group.add_maintainer(another_project_bot)
        end

        it 'continues sending email' do
          expect_next_instance_of(NotificationService) do |service|
            expect(service).to(
              receive(:bot_resource_access_token_about_to_expire)
                .with(project_bot, expiring_token.name, a_hash_including(days_to_expire: 7))
                .and_raise('boom!')
            )
            expect(service).to(
              receive(:bot_resource_access_token_about_to_expire)
                .with(another_project_bot, another_expiring_token.name, a_hash_including(days_to_expire: 7))
                .and_call_original
            )
          end

          worker.perform
        end
      end
    end
  end
end
