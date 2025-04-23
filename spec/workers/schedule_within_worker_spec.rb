# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ScheduleWithinWorker, feature_category: :scalability do
  let(:worker_class) { Class.new { def self.perform_in(_); end } }
  let(:worker_class_name) { 'MyScheduledWorker' }

  before do
    stub_const(worker_class_name, worker_class)
  end

  describe '#perform' do
    subject(:execution) { described_class.new.perform(args) }

    context 'when all arguments are valid' do
      let(:within_minutes) { 10 }
      let(:selected_minute) { 5 }
      let(:args) { { 'worker_class' => worker_class_name, 'within_minutes' => within_minutes } }

      before do
        allow(Random).to receive(:rand).with(within_minutes).and_return(selected_minute)
      end

      it 'schedules the worker to run after a random number of minutes' do
        expect(worker_class).to receive(:perform_in).with(selected_minute.minutes)

        execution
      end

      it 'logs metadata about the scheduled job' do
        expect_next_instance_of(described_class) do |worker|
          expect(worker).to receive(:log_hash_metadata_on_done).with({
            worker_class: worker_class_name,
            within_minutes: within_minutes,
            selected_minute: selected_minute
          })
        end

        execution
      end
    end

    context 'when worker_class is missing' do
      let(:args) { { 'within_minutes' => 10 } }

      it 'raises an ArgumentError' do
        expect { execution }.to raise_error(ArgumentError, 'worker_class is a required argument')
      end
    end

    context 'when within_minutes is missing' do
      let(:args) { { 'worker_class' => worker_class_name } }

      it 'raises an ArgumentError' do
        expect { execution }.to raise_error(ArgumentError, 'within_minutes must be greater than 1')
      end
    end

    context 'when within_minutes is less than 2' do
      let(:args) { { 'worker_class' => worker_class_name, 'within_minutes' => 1 } }

      it 'raises an ArgumentError' do
        expect { execution }.to raise_error(ArgumentError, 'within_minutes must be greater than 1')
      end
    end

    context 'when within_minutes is a string' do
      let(:args) { { 'worker_class' => worker_class_name, 'within_minutes' => '5' } }

      it 'converts it to an integer and schedules the worker' do
        expect(Random).to receive(:rand).with(5).and_return(3)
        expect(worker_class).to receive(:perform_in).with(3.minutes)

        execution
      end
    end
  end
end
