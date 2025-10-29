# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::QueryAnalyzers::Capture, query_analyzers: false, feature_category: :database do
  let(:analyzer) { described_class }
  let(:raw) { 'SELECT * FROM users' }
  let(:db_config) { instance_double(ActiveRecord::DatabaseConfigurations::HashConfig, name: 'main_replica') }
  let(:pool) { instance_double(ActiveRecord::ConnectionAdapters::ConnectionPool, db_config: db_config) }
  let(:connection) { instance_double(ActiveRecord::ConnectionAdapters::PostgreSQLAdapter, pool: pool) }
  let(:parsed) { instance_double(Gitlab::Database::QueryAnalyzer::Parsed, connection: connection, raw: raw) }
  let(:task) { instance_double(Gitlab::Database::Capture::Task, database_name: 'main') }

  before do
    allow(Gitlab::Runtime).to receive(:application?).and_return(true)
  end

  after do
    # Clears analyzers list after each test to reload the state of `enabled?` method
    Thread.current[:query_analyzer_enabled_analyzers] = []
  end

  describe '.enabled?' do
    context 'when running in application mode' do
      it 'returns true' do
        expect(analyzer.enabled?).to be true
      end
    end

    context 'when not running in application mode' do
      before do
        allow(Gitlab::Runtime).to receive(:application?).and_return(false)
      end

      it 'returns false' do
        expect(analyzer.enabled?).to be false
      end
    end
  end

  describe '.analyze' do
    before do
      stub_feature_flags(database_capture: true)
      allow(Gitlab::Database::Capture::Tasks).to receive(:[]).with('main').and_return(task)
      allow(task).to receive(:push)
    end

    it 'adds the raw query to the appropriate queue' do
      expected_event = { 'raw' => 'SELECT * FROM users' }

      expect(task).to receive(:push).with(expected_event)

      analyzer.analyze(parsed)
    end

    it 'extracts the database name correctly' do
      expect(Gitlab::Database::Capture::Tasks).to receive(:[]).with('main').and_return(task)

      analyzer.analyze(parsed)
    end

    context 'when feature flag is disabled' do
      before do
        stub_feature_flags(database_capture: false)
      end

      it 'does not add to the queue' do
        expect(task).not_to receive(:push)

        analyzer.analyze(parsed)
      end
    end
  end

  context 'when integrated with QueryAnalyzer' do
    before do
      Gitlab::Database::QueryAnalyzer.instance.begin!([analyzer])
    end

    it 'calls analyze when a query is processed' do
      expect(analyzer).to receive(:analyze)

      process_sql(raw, 'load')
    end
  end

  private

  def process_sql(sql, event_name)
    Gitlab::Database::QueryAnalyzer.instance.within do
      Gitlab::Database::QueryAnalyzer.instance.send(:process_sql, sql, ActiveRecord::Base.connection, event_name)
    end
  end
end
