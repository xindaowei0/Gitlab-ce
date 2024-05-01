# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Internal Events matchers', :clean_gitlab_redis_shared_state, feature_category: :service_ping do
  let_it_be(:user_1) { create(:user) }
  let_it_be(:user_2) { create(:user) }
  let_it_be(:group_1) { create(:group) }
  let_it_be(:group_2) { create(:group) }

  def track_event(event: nil, user: nil, group: nil)
    Gitlab::InternalEvents.track_event(
      event || 'g_compliance_dashboard',
      user: user || user_1,
      namespace: group || group_1
    )
  end

  shared_examples 'matcher and negated matcher both raise expected error' do |(matcher, *args), expected_error|
    specify do
      expect do
        expect { track_event }.to send(matcher, *args)
      end.to raise_error ArgumentError, expected_error

      expect do
        expect { track_event }.to send("not_#{matcher}", *args)
      end.to raise_error ArgumentError, expected_error
    end
  end

  describe ':trigger_internal_events' do
    it 'raises error if no events are passed to :trigger_internal_events' do
      expect do
        expect { nil }.to trigger_internal_events
      end.to raise_error ArgumentError, 'trigger_internal_events matcher requires events argument'
    end

    it 'does not raises error if no events are passed to :not_trigger_internal_events' do
      expect do
        expect { nil }.to not_trigger_internal_events
      end.not_to raise_error
    end

    it_behaves_like 'matcher and negated matcher both raise expected error',
      [:trigger_internal_events, 'bad_event_name'],
      "Unknown event 'bad_event_name'! trigger_internal_events matcher accepts only existing events"

    it 'bubbles up failure messages for :trigger_internal_events failures' do
      expect do
        expect { nil }.to trigger_internal_events('g_compliance_dashboard')
      end.to raise_error RSpec::Expectations::ExpectationNotMetError,
        "(Gitlab::InternalEvents).track_event(\"g_compliance_dashboard\", *(any args))\n    " \
        "expected: 1 time with arguments: (\"g_compliance_dashboard\", *(any args))\n    " \
        "received: 0 times"
    end

    it 'bubbles up failure messages for :not_trigger_internal_events failures' do
      expect do
        expect { track_event }.not_to trigger_internal_events('g_compliance_dashboard')
      end.to raise_error RSpec::Expectations::ExpectationNotMetError,
        "(Gitlab::InternalEvents).track_event(\"g_compliance_dashboard\", " \
        "{:namespace=>#<Group id:#{group_1.id} @group1>, :user=>#<User id:#{user_1.id} @user1>})\n    " \
        "expected: 0 times with arguments: (\"g_compliance_dashboard\", anything)\n    " \
        "received: 1 time with arguments: (\"g_compliance_dashboard\", " \
        "{:namespace=>#<Group id:#{group_1.id} @group1>, :user=>#<User id:#{user_1.id} @user1>})"
    end

    it 'handles events that should not be triggered' do
      expect { track_event }.to not_trigger_internal_events('web_ide_viewed')
    end

    it 'ignores extra/irrelevant triggered events' do
      expect do
        # web_ide_viewed event should not cause a failure when we're only testing g_compliance_dashboard
        Gitlab::InternalEvents.track_event('web_ide_viewed', user: user_1, namespace: group_1)
        Gitlab::InternalEvents.track_event('g_compliance_dashboard', user: user_1, namespace: group_1)
      end.to trigger_internal_events('g_compliance_dashboard')
    end

    it 'accepts chained event counts like #receive for multiple different events' do
      expect do
        # #track_event and #trigger_internal_events should be order independent
        Gitlab::InternalEvents.track_event('g_compliance_dashboard', user: user_1, namespace: group_1)
        Gitlab::InternalEvents.track_event('g_compliance_dashboard', user: user_2, namespace: group_2)
        Gitlab::InternalEvents.track_event('web_ide_viewed', user: user_2, namespace: group_2)
        Gitlab::InternalEvents.track_event('web_ide_viewed', user: user_2, namespace: group_2)
        Gitlab::InternalEvents.track_event('g_compliance_dashboard', user: user_1, namespace: group_1)
      end.to trigger_internal_events('g_compliance_dashboard')
          .with(user: user_1, namespace: group_1)
          .at_least(:once)
        .and trigger_internal_events('web_ide_viewed')
          .with(user: user_2, namespace: group_2)
          .exactly(2).times
        .and trigger_internal_events('g_compliance_dashboard')
          .with(user: user_2, namespace: group_2)
          .once
    end
  end

  describe ':increment_usage_metrics' do
    it_behaves_like 'matcher and negated matcher both raise expected error',
      [:increment_usage_metrics],
      'increment_usage_metrics matcher requires key_paths argument'

    it_behaves_like 'matcher and negated matcher both raise expected error',
      [:increment_usage_metrics, 'redis_hll_counters.bad_metric_name'],
      "Cannot find metric definition for 'redis_hll_counters.bad_metric_name'!"

    it_behaves_like 'matcher and negated matcher both raise expected error',
      [:increment_usage_metrics, 'g_compliance_dashboard'],
      "Cannot find metric definition for 'g_compliance_dashboard' " \
      "-- did you mean 'compliance_unique_visits.g_compliance_dashboard'?"

    context 'when :increment_usage_metrics should fail' do
      context 'with a single metric failure' do
        subject(:assertion) do
          expect { nil }.to increment_usage_metrics('redis_hll_counters.compliance.g_compliance_dashboard_weekly')
        end

        it 'returns a meaningful failure message for :increment_usage_metrics' do
          expect { assertion }.to raise_error RSpec::Expectations::ExpectationNotMetError,
            "expected metric redis_hll_counters.compliance.g_compliance_dashboard_weekly to be incremented by 1\n  " \
            "->  value went from 0 to 0"
        end
      end

      context 'with a multiple metric failures' do
        subject(:assertion) do
          expect { nil }.to increment_usage_metrics(
            'redis_hll_counters.compliance.g_compliance_dashboard_weekly',
            'redis_hll_counters.compliance.g_compliance_dashboard_monthly'
          )
        end

        it 'returns a meaningful failure message for :increment_usage_metrics' do
          expect { assertion }.to raise_error RSpec::Expectations::ExpectationNotMetError,
            "expected metric redis_hll_counters.compliance.g_compliance_dashboard_weekly to be incremented by 1\n  " \
            "->  value went from 0 to 0\n" \
            "expected metric redis_hll_counters.compliance.g_compliance_dashboard_monthly to be incremented by 1\n  " \
            "->  value went from 0 to 0"
        end
      end

      context 'with a multiple metric failures across chained assertions' do
        subject(:assertion) do
          expect { nil }
            .to increment_usage_metrics('redis_hll_counters.compliance.g_compliance_dashboard_weekly')
            .and increment_usage_metrics('redis_hll_counters.compliance.g_compliance_dashboard_monthly')
        end

        it 'returns a meaningful failure message for :increment_usage_metrics' do
          expect { assertion }.to raise_error RSpec::Expectations::ExpectationNotMetError,
            "   expected metric redis_hll_counters.compliance.g_compliance_dashboard_weekly " \
            "to be incremented by 1\n     ->  value went from 0 to 0\n\n" \
            "...and:\n\n   " \
            "expected metric redis_hll_counters.compliance.g_compliance_dashboard_monthly " \
            "to be incremented by 1\n     ->  value went from 0 to 0"
        end
      end
    end

    context 'when :not_increment_usage_metrics should fail' do
      context 'with a single metric failure' do
        subject(:assertion) do
          expect { track_event }
            .not_to increment_usage_metrics('redis_hll_counters.compliance.g_compliance_dashboard_weekly')
        end

        it 'returns a meaningful failure message for :increment_usage_metrics' do
          expect { assertion }.to raise_error RSpec::Expectations::ExpectationNotMetError,
            "expected metric redis_hll_counters.compliance.g_compliance_dashboard_weekly not to be incremented\n  " \
            "->  value went from 0 to 1"
        end
      end

      context 'with a multiple metric failures' do
        subject(:assertion) do
          expect { track_event }.not_to increment_usage_metrics(
            'redis_hll_counters.compliance.g_compliance_dashboard_weekly',
            'redis_hll_counters.compliance.g_compliance_dashboard_monthly'
          )
        end

        it 'returns a meaningful failure message for :increment_usage_metrics' do
          expect { assertion }.to raise_error RSpec::Expectations::ExpectationNotMetError,
            "expected metric redis_hll_counters.compliance.g_compliance_dashboard_weekly not to be incremented\n  " \
            "->  value went from 0 to 1\n" \
            "expected metric redis_hll_counters.compliance.g_compliance_dashboard_monthly not to be incremented\n  " \
            "->  value went from 0 to 1"
        end
      end

      context 'with a multiple metric failures across chained assertions' do
        subject(:assertion) do
          expect { track_event }
            .to not_increment_usage_metrics('redis_hll_counters.compliance.g_compliance_dashboard_weekly')
            .and not_increment_usage_metrics('redis_hll_counters.compliance.g_compliance_dashboard_monthly')
        end

        it 'returns a meaningful failure message for :increment_usage_metrics' do
          expect { assertion }.to raise_error RSpec::Expectations::ExpectationNotMetError,
            "   expected metric redis_hll_counters.compliance.g_compliance_dashboard_weekly " \
            "not to be incremented\n     ->  value went from 0 to 1\n\n" \
            "...and:\n\n   " \
            "expected metric redis_hll_counters.compliance.g_compliance_dashboard_monthly " \
            "not to be incremented\n     ->  value went from 0 to 1"
        end
      end
    end

    it 'handles database-based metrics' do
      expect { create(:issue) }
        .to increment_usage_metrics(
          'usage_activity_by_stage.plan.issues',
          'usage_activity_by_stage_monthly.plan.issues')
    end

    it 'accepts chained metric counts like #change' do
      expect do
        Gitlab::InternalEvents.track_event('g_compliance_dashboard', user: user_1, namespace: group_1)
        Gitlab::InternalEvents.track_event('g_compliance_dashboard', user: user_2, namespace: group_2)
        Gitlab::InternalEvents.track_event('web_ide_viewed', user: user_1, namespace: group_1)
        Gitlab::InternalEvents.track_event('web_ide_viewed', user: user_1, namespace: group_1)
        Gitlab::InternalEvents.track_event('g_compliance_dashboard', user: user_1, namespace: group_1)
      end.to increment_usage_metrics(
        'redis_hll_counters.compliance.g_compliance_dashboard_weekly',
        'redis_hll_counters.compliance.g_compliance_dashboard_monthly').by(2)
      .and increment_usage_metrics('counts.web_ide_views').from(0).to(2)
    end

    it 'handles non-integer values [ALPHA] (not strictly supported)' do
      expect { stub_const('Gitlab::VERSION', '11.10') }
        .to increment_usage_metrics('version')
        .to('11.10')
    end
  end

  context 'when chaining both matchers' do
    it 'handles triggering events that increment metrics' do
      expect { track_event }
        .to trigger_internal_events('g_compliance_dashboard').with(user: user_1, namespace: group_1)
        .and increment_usage_metrics(
          'redis_hll_counters.compliance.g_compliance_dashboard_weekly',
          'redis_hll_counters.compliance.g_compliance_dashboard_monthly')
    end

    it 'handles triggering events that do not increment metrics' do
      track_event # increment metric before triggering duplicate event

      expect { track_event }
        .to trigger_internal_events('g_compliance_dashboard').with(user: user_1, namespace: group_1)
        .and not_increment_usage_metrics(
          'redis_hll_counters.compliance.g_compliance_dashboard_weekly',
          'redis_hll_counters.compliance.g_compliance_dashboard_monthly')
    end

    it 'handles multiple triggered events and incremented metrics' do
      expect do
        Gitlab::InternalEvents.track_event('g_compliance_dashboard', user: user_1, namespace: group_1)
        Gitlab::InternalEvents.track_event('web_ide_viewed', user: user_1, namespace: group_1)
      end.to trigger_internal_events('g_compliance_dashboard', 'web_ide_viewed')
        .with(user: user_1, namespace: group_1)
        .and increment_usage_metrics(
          'redis_hll_counters.compliance.g_compliance_dashboard_weekly',
          'redis_hll_counters.compliance.g_compliance_dashboard_monthly',
          'counts.web_ide_views')
    end

    it 'handles chaining multiple triggered events and incremented metrics with different args' do
      expect do
        Gitlab::InternalEvents.track_event('g_compliance_dashboard', user: user_1, namespace: group_1)
        Gitlab::InternalEvents.track_event('web_ide_viewed', user: user_2, namespace: group_2)
      end.to trigger_internal_events('g_compliance_dashboard')
          .with(user: user_1, namespace: group_1)
        .and trigger_internal_events('web_ide_viewed')
          .with(user: user_2, namespace: group_2)
        .and increment_usage_metrics(
          'redis_hll_counters.compliance.g_compliance_dashboard_weekly',
          'redis_hll_counters.compliance.g_compliance_dashboard_monthly',
          'counts.web_ide_views')
    end

    it 'accepts other chained matchers with #and' do
      expect do
        user_1.touch # make a different change we can test
        track_event
      end.to increment_usage_metrics(
        'redis_hll_counters.compliance.g_compliance_dashboard_weekly',
        'redis_hll_counters.compliance.g_compliance_dashboard_monthly')
      .and trigger_internal_events('g_compliance_dashboard')
      .and change { user_1.reload.updated_at }
      .and not_change { User.count }
    end
  end
end
