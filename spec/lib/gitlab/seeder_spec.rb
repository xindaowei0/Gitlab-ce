# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Seeder, feature_category: :shared do
  describe Namespace do
    subject { described_class }

    it 'has not_mass_generated scope', quarantine: 'https://gitlab.com/gitlab-org/gitlab/-/issues/444919' do
      expect { described_class.not_mass_generated }.to raise_error(NoMethodError)

      Gitlab::Seeder.quiet do
        expect { Namespace.not_mass_generated }.not_to raise_error
      end
    end

    it 'includes NamespaceSeed module' do
      Gitlab::Seeder.quiet do
        is_expected.to include_module(Gitlab::Seeder::NamespaceSeed)
      end
    end
  end

  describe '.quiet' do
    let(:database_base_models) do
      {
        main: ActiveRecord::Base,
        ci: Ci::ApplicationRecord,
        sec: SecApplicationRecord
      }
    end

    it 'disables database logging' do
      allow(Gitlab::Database).to receive(:database_base_models)
        .and_return(database_base_models.with_indifferent_access)

      described_class.quiet do
        database_base_models.each do |name, model|
          expect(model.logger).to be_nil if database_exists?(name)
        end
      end

      database_base_models.each do |name, model|
        expect(model.logger).not_to be_nil if database_exists?(name)
      end
    end

    it 'disables mail deliveries' do
      expect(ActionMailer::Base.perform_deliveries).to eq(true)

      described_class.quiet do
        expect(ActionMailer::Base.perform_deliveries).to eq(false)
      end

      expect(ActionMailer::Base.perform_deliveries).to eq(true)
    end

    it 'disables new note notifications' do
      note = create(:note_on_issue)

      notification_service = NotificationService.new

      expect(notification_service).to receive(:send_new_note_notifications).twice

      notification_service.new_note(note)

      described_class.quiet do
        expect(notification_service.new_note(note)).to eq(nil)
      end

      notification_service.new_note(note)
    end

    it 'does not enable SafeRequestStore in production' do
      allow(Rails.env).to receive(:development?).and_return(false)
      expect(Gitlab::SafeRequestStore).not_to receive(:ensure_request_store)
      described_class.quiet { 1 }
    end

    it 'enables the SafeRequestStore in development' do
      allow(Rails.env).to receive(:development?).and_return(true)
      expect(Gitlab::SafeRequestStore).to receive(:ensure_request_store).and_call_original
      original_value = ENV['GITALY_DISABLE_REQUEST_LIMITS']
      described_class.quiet do
        expect(ENV['GITALY_DISABLE_REQUEST_LIMITS']).to eq('true')
      end
      expect(ENV['GITALY_DISABLE_REQUEST_LIMITS']).to eq(original_value)
    end
  end

  describe '.log_message' do
    it 'prepends timestamp to the logged message' do
      freeze_time do
        message = "some message."
        expect { described_class.log_message(message) }.to output(/#{Time.current}: #{message}/).to_stdout
      end
    end
  end

  describe '.parallel_each' do
    let(:test_array) { [1, 2, 3] }

    before do
      allow(Gitlab::GitalyClient).to receive(:clear_stubs!)
    end

    after do
      # Ensure @parallel flag is reset after each test
      described_class.instance_variable_set(:@parallel, false)
    end

    it 'clears Gitaly stubs and then processes the items in parallel' do
      expect(Gitlab::GitalyClient).to receive(:clear_stubs!)
      # we're communicating across forks
      reader, writer = IO.pipe
      pid_reader, pid_writer = IO.pipe
      described_class.parallel_each(test_array) do |item|
        writer.write("#{item},")
        pid_writer.write("#{Process.pid},")
      end
      writer.close
      pid_writer.close

      # Wait for all processes to complete and collect results
      Process.waitall
      results = reader.read.split(",").uniq.map(&:to_i).sort
      expect(results).to eq(test_array)
      pids = pid_reader.read.split(",").uniq.reject(&:blank?)
      expect(pids.size).to be > 1
    ensure
      pid_reader&.close
      reader&.close
    end

    it 'prevents nested calls by raising an error' do
      described_class.parallel_each([1]) do
        expect { described_class.parallel_each([2]) }
          .to raise_error('Nested Gitlab::Seeder.parallel_each calls are not allowed.')
      end
    end
  end
end
