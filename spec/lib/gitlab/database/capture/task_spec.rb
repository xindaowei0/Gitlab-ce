# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::Capture::Task, :aggregate_failures, feature_category: :database do
  context 'with capture' do
    let(:database_name) { 'main' }
    let(:chunk_max_statements) { 10 }
    let(:process_chunks) { 1 }
    let(:client_identifier) { 'f583dbe0' }

    subject(:capture_task) do
      described_class.new(database_name: database_name).tap do |instance|
        # We need to override chunk_max_statements to 10
        allow(instance).to receive(:chunk_max_statements).and_return(chunk_max_statements)

        # We need to stop the internal loop after 1 iteration
        iterations = 0
        allow(instance).to receive(:processing?) do
          instance.stop if (iterations += 1) > process_chunks
          instance.instance_variable_get(:@alive)
        end
      end
    end

    before do
      stub_const("#{described_class}::DEFAULT_SLEEP_TIME_SECONDS", 0.001)
      allow(Socket).to receive(:gethostname).and_return('localhost')
      allow(Process).to receive(:pid).and_return(123456)
      allow(ApplicationRecord.connection.load_balancer).to receive(:primary_write_location).and_return('0/0')
    end

    describe '#call' do
      it 'logs the correct events' do
        expect(Gitlab::AppLogger).to receive(:info).with({
          message: 'database capture task started',
          client_identifier: client_identifier,
          database_name: database_name
        }).once

        expect(Gitlab::AppLogger).to receive(:info).with({
          message: 'database capture processed a chunk',
          client_identifier: client_identifier,
          database_name: database_name,
          chunk_id: "v1-#{database_name}-#{client_identifier}-0-0/0",
          statements: 10
        }).once

        expect(Gitlab::AppLogger).to receive(:info).with({
          message: 'database capture processed a chunk',
          client_identifier: client_identifier,
          database_name: database_name,
          chunk_id: "v1-#{database_name}-#{client_identifier}-1-0/0",
          statements: 1
        }).once

        expect(Gitlab::AppLogger).to receive(:info).with({
          message: 'database capture task stopped',
          client_identifier: client_identifier,
          database_name: database_name,
          stop_reason: 'background task stopped'
        }).once

        (chunk_max_statements + 1).times do
          capture_task.push('item')
        end

        capture_task.call
      end
    end
  end
end
