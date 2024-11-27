# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::UsageDataCounters::QuickActionActivityUniqueCounter, :clean_gitlab_redis_shared_state do
  let(:user) { build(:user, id: 1) }
  let(:project) { build(:project, id: 1) }
  let(:note) { build(:note, author: user) }
  let(:args) { nil }
  let(:expected_metrics) do
    [
      "redis_hll_counters.quickactions.i_quickactions_#{action}_weekly",
      "redis_hll_counters.quickactions.i_quickactions_#{action}_monthly"
    ]
  end

  shared_examples_for 'a tracked quick action internal event' do
    it 'tracks the event and increments related metrics' do
      expect { subject }
        .to trigger_internal_events('execute_quickaction')
        .with(user: user, project: project, additional_properties: { label: action, property: 'Issue' })
        .and increment_usage_metrics(
          *expected_metrics,
          'redis_hll_counters.quickactions.quickactions_total_unique_counts_monthly',
          'redis_hll_counters.quickactions.quickactions_total_unique_counts_weekly'
        )
    end
  end

  subject do
    described_class.track_unique_action(quickaction_name, args: args, user: user, project: project, context: 'Issue')
  end

  describe '.track_unique_action' do
    let(:quickaction_name) { 'approve' }
    let(:action) { 'approve' }

    it_behaves_like 'a tracked quick action internal event'
  end

  context 'when tracking react' do
    let(:quickaction_name) { 'react' }
    let(:action) { 'award' }

    it_behaves_like 'a tracked quick action internal event'
  end

  context 'tracking assigns' do
    let(:quickaction_name) { 'assign' }

    context 'single assignee' do
      let(:args) { '@one' }
      let(:action) { 'assign_single' }

      it_behaves_like 'a tracked quick action internal event'
    end

    context 'multiple assignees' do
      let(:args) { '@one @two' }
      let(:action) { 'assign_multiple' }

      it_behaves_like 'a tracked quick action internal event'
    end

    context 'assigning "me"' do
      let(:args) { 'me' }
      let(:action) { 'assign_self' }

      it_behaves_like 'a tracked quick action internal event'
    end

    context 'assigning a reviewer' do
      let(:quickaction_name) { 'assign_reviewer' }
      let(:action) { 'assign_reviewer' }

      it_behaves_like 'a tracked quick action internal event'
    end

    context 'assigning a reviewer with request review alias' do
      let(:quickaction_name) { 'request_review' }
      let(:action) { 'assign_reviewer' }

      it_behaves_like 'a tracked quick action internal event'
    end
  end

  context 'tracking copy_metadata' do
    let(:quickaction_name) { 'copy_metadata' }

    context 'for issues' do
      let(:args) { '#123' }
      let(:action) { 'copy_metadata_issue' }

      it_behaves_like 'a tracked quick action internal event'
    end

    context 'for merge requests' do
      let(:args) { '!123' }
      let(:action) { 'copy_metadata_merge_request' }

      it_behaves_like 'a tracked quick action internal event'
    end
  end

  context 'tracking spend' do
    let(:quickaction_name) { 'spend' }

    context 'adding time' do
      let(:args) { '1d' }
      let(:action) { 'spend_add' }

      it_behaves_like 'a tracked quick action internal event'
    end

    context 'removing time' do
      let(:args) { '-1d' }
      let(:action) { 'spend_subtract' }

      it_behaves_like 'a tracked quick action internal event'
    end
  end

  context 'tracking spent' do
    let(:quickaction_name) { 'spent' }

    context 'adding time' do
      let(:args) { '1d' }
      let(:action) { 'spend_add' }

      it_behaves_like 'a tracked quick action internal event'
    end

    context 'removing time' do
      let(:args) { '-1d' }
      let(:action) { 'spend_subtract' }

      it_behaves_like 'a tracked quick action internal event'
    end
  end

  context 'tracking unassign' do
    let(:quickaction_name) { 'unassign' }

    context 'unassigning everyone' do
      let(:action) { 'unassign_all' }

      it_behaves_like 'a tracked quick action internal event'
    end

    context 'unassigning specific users' do
      let(:args) { '@hello' }
      let(:action) { 'unassign_specific' }

      it_behaves_like 'a tracked quick action internal event'
    end
  end

  context 'tracking unlabel' do
    context 'called as unlabel' do
      let(:quickaction_name) { 'unlabel' }

      context 'removing all labels' do
        let(:action) { 'unlabel_all' }

        it_behaves_like 'a tracked quick action internal event'
      end

      context 'removing specific labels' do
        let(:args) { '~wow' }
        let(:action) { 'unlabel_specific' }

        it_behaves_like 'a tracked quick action internal event'
      end
    end

    context 'called as remove_label' do
      let(:quickaction_name) { 'remove_label' }
      let(:action) { 'unlabel_all' }

      it_behaves_like 'a tracked quick action internal event'
    end
  end

  context 'when tracking add_email', feature_category: :service_desk do
    let(:quickaction_name) { 'add_email' }
    let(:expected_metrics) do
      [
        "counts.count_total_i_quickactions_#{action}_weekly",
        "counts.count_total_i_quickactions_#{action}_monthly"
      ]
    end

    context 'with single email' do
      let(:args) { 'someone@gitlab.com' }
      let(:action) { 'add_email_single' }

      it_behaves_like 'a tracked quick action internal event'
    end

    context 'with multiple emails' do
      let(:args) { 'someone@gitlab.com another@gitlab.com' }
      let(:action) { 'add_email_multiple' }

      it_behaves_like 'a tracked quick action internal event'
    end
  end

  context 'when tracking remove_email', feature_category: :service_desk do
    let(:quickaction_name) { 'remove_email' }
    let(:expected_metrics) do
      [
        "count_distinct_user_id_from_i_quickactions_#{action}_weekly",
        "count_distinct_user_id_from_i_quickactions_#{action}_monthly"
      ]
    end

    context 'with single email' do
      let(:args) { 'someone@gitlab.com' }
      let(:action) { 'remove_email_single' }

      it_behaves_like 'a tracked quick action internal event'
    end

    context 'with multiple emails' do
      let(:args) { 'someone@gitlab.com another@gitlab.com' }
      let(:action) { 'remove_email_multiple' }

      it_behaves_like 'a tracked quick action internal event'
    end
  end

  context 'when tracking convert_to_ticket', feature_category: :service_desk do
    let(:quickaction_name) { 'convert_to_ticket' }
    let(:action) { 'convert_to_ticket' }
    let(:expected_metrics) do
      [
        'counts.count_total_i_quickactions_convert_to_ticket_weekly',
        'counts.count_total_i_quickactions_convert_to_ticket_monthly'
      ]
    end

    it_behaves_like 'a tracked quick action internal event'
  end
end
