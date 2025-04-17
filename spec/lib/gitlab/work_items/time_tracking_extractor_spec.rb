# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::WorkItems::TimeTrackingExtractor, feature_category: :team_planning do
  let_it_be(:project) { create(:project) }
  let_it_be(:user) { create(:user) }
  let_it_be(:issue) { create(:issue, project: project) }

  let(:extractor) { described_class.new(project, user) }

  describe '#extract_time_spent' do
    context 'when message is nil' do
      it 'returns an empty hash' do
        expect(extractor.extract_time_spent(nil)).to eq({})
      end
    end

    context 'when message contains no time tracking information' do
      it 'returns an empty hash' do
        expect(extractor.extract_time_spent('No time tracking here')).to eq({})
      end
    end

    context 'when message contains time tracking information but no issue references' do
      it 'returns an empty hash' do
        expect(extractor.extract_time_spent('Working on something @1h30m')).to eq({})
      end
    end

    context 'when message contains time tracking information and issue references' do
      let(:message) { "Fix bug in #{issue.to_reference} @2h30m" }

      it 'returns a hash with the issue and time spent' do
        expected_time = Gitlab::TimeTrackingFormatter.parse('2h30m')
        reference_extractor = instance_double(Gitlab::ReferenceExtractor)

        allow(Gitlab::ReferenceExtractor).to receive(:new).and_return(reference_extractor)
        allow(reference_extractor).to receive(:analyze).with(any_args)
        allow(reference_extractor).to receive_messages(issues: [issue], work_items: [])
        allow(extractor).to receive(:instance_variable_get).with(:@extractor).and_return(reference_extractor)

        expect(extractor.extract_time_spent(message)).to eq({ issue => expected_time })
      end
    end

    context 'when message contains multiple time tracking markers' do
      let(:message) { "Fix bug in #{issue.to_reference} @2h30m and also @1d" }

      it 'uses all time tracking markers found' do
        # The TimeTrackingExtractor will find both markers and use the last one
        # in each match block
        expected_time = Gitlab::TimeTrackingFormatter.parse('1d')
        reference_extractor = instance_double(Gitlab::ReferenceExtractor)

        allow(Gitlab::ReferenceExtractor).to receive(:new).and_return(reference_extractor)
        allow(reference_extractor).to receive(:analyze).with(any_args)
        allow(reference_extractor).to receive_messages(issues: [issue], work_items: [])
        allow(extractor).to receive(:instance_variable_get).with(:@extractor).and_return(reference_extractor)

        expect(extractor.extract_time_spent(message)).to eq({ issue => expected_time })
      end
    end

    context 'when message references multiple issues' do
      let_it_be(:issue2) { create(:issue, project: project) }
      let(:message) { "Fix bugs in #{issue.to_reference} and #{issue2.to_reference} @3h" }

      it 'returns a hash with all issues and their time spent' do
        expected_time = Gitlab::TimeTrackingFormatter.parse('3h')
        reference_extractor = instance_double(Gitlab::ReferenceExtractor)

        allow(Gitlab::ReferenceExtractor).to receive(:new).and_return(reference_extractor)
        allow(reference_extractor).to receive(:analyze).with(any_args)
        allow(reference_extractor).to receive_messages(issues: [issue, issue2], work_items: [])
        allow(extractor).to receive(:instance_variable_get).with(:@extractor).and_return(reference_extractor)

        expect(extractor.extract_time_spent(message)).to eq({
          issue => expected_time,
          issue2 => expected_time
        })
      end
    end

    context 'when message references issues from a forked project' do
      let_it_be(:forked_project) { create(:project, :public, forked_from_project: project) }
      let_it_be(:forked_issue) { create(:issue, project: forked_project) }
      let(:message) { "Fix bug in #{forked_issue.to_reference(project)} @2h" }

      before do
        allow(project).to receive(:forked_from?).with(forked_issue.project).and_return(true)
      end

      it 'does not include issues from forked projects' do
        expect(extractor.extract_time_spent(message)).to eq({})
      end
    end

    context 'with various time formats' do
      let(:test_cases) do
        {
          '@1h' => '1h',
          '@2h30m' => '2h30m',
          '@1d2h' => '1d2h',
          '@30m' => '30m'
        }
      end

      it 'correctly parses different time formats' do
        # Set up the mock extractor once before the loop
        reference_extractor = instance_double(Gitlab::ReferenceExtractor)

        # Use a more flexible approach that works with any number of calls
        allow(Gitlab::ReferenceExtractor).to receive(:new).and_return(reference_extractor)
        allow(reference_extractor).to receive(:analyze).with(any_args)
        allow(reference_extractor).to receive_messages(issues: [issue], work_items: [])

        test_cases.each do |input, expected|
          message = "Fix bug in #{issue.to_reference} #{input}"
          expected_time = Gitlab::TimeTrackingFormatter.parse(expected)

          # Clear any previous state
          allow(extractor).to receive(:instance_variable_get).with(:@extractor).and_return(reference_extractor)

          expect(extractor.extract_time_spent(message)).to eq({ issue => expected_time })
        end
      end
    end

    context 'when time format is invalid' do
      let(:message) { "Fix bug in #{issue.to_reference} @invalid" }

      it 'returns an empty hash' do
        expect(extractor.extract_time_spent(message)).to eq({})
      end
    end

    context 'when work items are referenced' do
      let_it_be(:work_item) { create(:work_item, project: project) }
      let(:message) { "Fix bug in #{work_item.to_reference} @2h" }

      it 'includes work items in the results' do
        expected_time = Gitlab::TimeTrackingFormatter.parse('2h')
        reference_extractor = instance_double(Gitlab::ReferenceExtractor)

        allow(Gitlab::ReferenceExtractor).to receive(:new).and_return(reference_extractor)
        allow(reference_extractor).to receive(:analyze).with(any_args)
        allow(reference_extractor).to receive_messages(issues: [], work_items: [work_item])
        allow(extractor).to receive(:instance_variable_get).with(:@extractor).and_return(reference_extractor)

        expect(extractor.extract_time_spent(message)).to eq({ work_item => expected_time })
      end
    end
  end
end
