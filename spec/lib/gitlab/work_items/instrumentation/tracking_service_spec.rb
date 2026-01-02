# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::WorkItems::Instrumentation::TrackingService, feature_category: :portfolio_management do
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project, developers: user) }
  let_it_be(:work_item) { create(:work_item, project: project) }

  let(:other_user) { create(:user) }

  let(:service) { described_class.new(**service_params) }
  let(:service_params) { base_params.merge(additional_params) }
  let(:base_params) { { work_item: work_item, current_user: user } }
  let(:additional_params) { {} }

  let!(:expected_properties) do
    {
      user: user,
      project: project,
      namespace: project.project_namespace,
      additional_properties: {
        label: work_item.work_item_type.name,
        property: "Developer"
      }
    }
  end

  describe '#initialize' do
    context 'with valid parameters' do
      it 'initializes successfully with an event' do
        expect do
          described_class.new(
            work_item: work_item,
            current_user: user,
            event: Gitlab::WorkItems::Instrumentation::EventActions::NOTE_CREATE
          )
        end.not_to raise_error
      end

      it 'initializes successfully with nil event' do
        expect do
          described_class.new(
            work_item: work_item,
            current_user: user,
            event: nil,
            old_associations: {}
          )
        end.not_to raise_error
      end
    end

    context 'with invalid parameters' do
      it 'raises ArgumentError when work_item is not an Issue' do
        expect do
          described_class.new(
            work_item: 'not an issue',
            current_user: user,
            event: nil
          )
        end.to raise_error(ArgumentError)
      end

      it 'raises ArgumentError when current_user is not a User' do
        expect do
          described_class.new(
            work_item: work_item,
            current_user: 'not a user',
            event: nil
          )
        end.to raise_error(ArgumentError)
      end

      it 'raises ArgumentError when event is invalid' do
        expect do
          described_class.new(
            work_item: work_item,
            current_user: user,
            event: 'invalid_event'
          )
        end.to raise_error(ArgumentError)
      end
    end
  end

  describe '#execute', :clean_gitlab_redis_shared_state do
    context 'when event is provided directly' do
      let(:additional_params) { { event: ::Gitlab::WorkItems::Instrumentation::EventActions::NOTE_DESTROY } }

      it 'triggers the single event' do
        expect { service.execute }
          .to trigger_internal_events('work_item_note_destroy')
          .with(expected_properties)
      end
    end

    context 'when detecting changes automatically' do
      let(:additional_params) { { old_associations: old_associations } }
      let(:old_associations) { {} }

      before do
        allow(work_item).to receive(:previous_changes).and_return(previous_changes)
      end

      context 'with no changes' do
        let(:previous_changes) { {} }

        it 'does not trigger any events' do
          expect { service.execute }.not_to trigger_internal_events
        end
      end

      [
        %w[title work_item_title_update],
        %w[description work_item_description_update],
        %w[milestone_id work_item_milestone_update],
        %w[weight work_item_weight_update],
        %w[sprint_id work_item_iteration_update],
        %w[health_status work_item_health_status_update],
        %w[due_date work_item_due_date_update],
        %w[start_date work_item_start_date_update],
        %w[time_estimate work_item_time_estimate_update]
      ].each do |attribute, event_name|
        context "when #{attribute} changes" do
          let(:previous_changes) { { attribute => %w[old new] } }

          it "triggers #{event_name}" do
            expect { service.execute }
              .to trigger_internal_events(event_name)
              .with(expected_properties)
          end
        end
      end

      {
        assignees: {
          old: ->(user) { [user] },
          new: ->(other) { [other] },
          event: 'work_item_assignees_update'
        },
        confidential: {
          old: ->(_) { false },
          new: ->(_) { true },
          event: 'work_item_confidentiality_enable'
        },
        labels: {
          old: ->(_) { ['bug'] },
          new: ->(_) { %w[bug feature] },
          event: 'work_item_labels_update'
        },
        total_time_spent: {
          old: ->(_) { 1800 },
          new: ->(_) { 5400 },
          event: 'work_item_time_spent_update'
        }
      }.each do |association, config|
        context "when #{association} changes" do
          let(:old_associations) { { association => config[:old].call(user) } }
          let(:previous_changes) { {} }

          before do
            allow(work_item).to receive(association).and_return(config[:new].call(other_user))
          end

          it "triggers #{config[:event]}" do
            expect { service.execute }
              .to trigger_internal_events(config[:event])
              .with(expected_properties)
          end
        end

        context "when #{association} does not change" do
          let(:value) { config[:old].call(user) }
          let(:old_associations) { { association => value } }
          let(:previous_changes) { {} }

          before do
            allow(work_item).to receive(association).and_return(value)
          end

          it "does not trigger #{config[:event]}" do
            expect { service.execute }.not_to trigger_internal_events(config[:event])
          end
        end

        context 'with multiple simultaneous changes' do
          let(:previous_changes) { { 'title' => %w[old new], 'description' => %w[old new] } }
          let(:old_associations) { { assignees: [user] } }

          before do
            allow(work_item).to receive(:assignees).and_return([other_user])
          end

          it 'triggers all relevant events' do
            expect { service.execute }
              .to trigger_internal_events(
                'work_item_title_update',
                'work_item_description_update',
                'work_item_assignees_update'
              ).with(expected_properties)
          end
        end
      end
    end
  end
end
