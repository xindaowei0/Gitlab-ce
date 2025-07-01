# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'load_balancing', feature_category: :cell do
  context 'with replica hosts configured', :delete, :reestablished_active_record_base do
    subject(:initialize_load_balancer) do
      load Rails.root.join('config/initializers/load_balancing.rb')
    end

    before do
      # Stub out middleware call, as not idempotent
      allow(Gitlab::Application.instance.middleware).to receive(:use)

      # Setup host-based load balancing
      # Patch in our load balancer config, simply pointing at the test database twice
      allow(Gitlab::Database::LoadBalancing::Configuration).to receive(:for_model) do |base_model|
        db_host = base_model.connection_pool.db_config.host

        Gitlab::Database::LoadBalancing::Configuration.new(base_model, [db_host, db_host])
      end
    end

    after do
      # reset load balancing to original state
      allow(Gitlab::Database::LoadBalancing::Configuration).to receive(:for_model).and_call_original
      allow(Gitlab::Cluster::LifecycleEvents).to receive(:in_clustered_puma?).and_call_original

      load Rails.root.join('config/initializers/load_balancing.rb')
    end

    it 'configures load balancer with two replica hosts' do
      expect(ApplicationRecord.connection.load_balancer.configuration.hosts.size).to eq(0)
      expect(Ci::ApplicationRecord.connection.load_balancer.configuration.hosts.size).to eq(0)

      initialize_load_balancer

      expect(ApplicationRecord.connection.load_balancer.configuration.hosts.size).to eq(2)
      expect(Ci::ApplicationRecord.connection.load_balancer.configuration.hosts.size).to eq(2)
    end

    context 'for a clustered puma worker' do
      let!(:group) { create(:group, name: 'my group') }

      before do
        # Pretend we are in clustered environment
        allow(Gitlab::Cluster::LifecycleEvents).to receive(:in_clustered_puma?).and_return(true)
      end

      it 'configures load balancer to have two replica hosts' do
        initialize_load_balancer

        simulate_puma_worker do
          expect(ApplicationRecord.connection.load_balancer.configuration.hosts.size).to eq(2)
          expect(Ci::ApplicationRecord.connection.load_balancer.configuration.hosts.size).to eq(2)
        end
      end

      # We tried using Process.fork for a more realistic simulation
      # but run into bugs where GPRC cannot be used before forking processes.
      # See https://gitlab.com/gitlab-org/gitlab/-/issues/333184#note_1081658113
      def simulate_puma_worker
        # Called in https://github.com/rails/rails/blob/6-1-stable/activerecord/lib/active_record/connection_adapters/pool_config.rb#L73
        ActiveRecord::ConnectionAdapters::PoolConfig.discard_pools!

        # Called in config/puma.rb
        Gitlab::Cluster::LifecycleEvents.do_worker_start

        yield
      end

      it 'makes a read query successfully' do
        # Clear any previous sticky writes
        ::Gitlab::Database::LoadBalancing::SessionMap.clear_session

        initialize_load_balancer

        group_name = simulate_puma_worker do
          Group.find_by_name('my group').name
        end

        expect(group_name).to eq(group.name)
      end

      it 'makes a write query successfully' do
        initialize_load_balancer

        expect do
          simulate_puma_worker do
            Group.touch_all
          end

          group.reload
        end.to change(group, :updated_at)
      end
    end
  end

  describe Gitlab::Database::LoadBalancing do
    describe '.base_models' do
      it 'returns the models to apply load balancing to' do
        models = described_class.base_models

        expect(models).to include(ActiveRecord::Base)
        expect(models).to include(Ci::ApplicationRecord) if Gitlab::Database.has_config?(:ci)
      end

      it 'returns the models as a frozen array' do
        expect(described_class.base_models).to be_frozen
      end
    end
  end

  describe Gitlab::Database::LoadBalancing::Callbacks do
    describe '.metrics_host_gauge' do
      it 'sets prometheus metric', :reestablished_active_record_base do
        expect(described_class).to receive(:metrics_host_gauge)
          .with({}, 1).and_call_original

        # Metric will be set once configured host list:
        # - 1 host since we only have primary
        # - this test will fail if running CI against replicas
        model = Gitlab::Database::LoadBalancing.base_models.first
        Gitlab::Database::LoadBalancing::Setup.new(model).setup

        metric = ::Prometheus::Client.registry.get(:db_load_balancing_hosts)
        expect(metric).not_to be_nil
        expect(metric.values[{}].get).to eq(1)
      end
    end

    context 'when sticking connection', :database_replica, :redis, :request_store do
      let(:key) { 'database-load-balancing/write-location/main/user/100' }
      let(:wal) { '0/D525E3A8' }

      it 'does set latest WAL and unstick once caught-up' do
        allow(ApplicationRecord.load_balancer).to receive(:primary_write_location).and_return(wal)

        expect(described_class).to receive(:set_wal_for)
          .with(key, wal, ex: 30)
          .and_call_original

        expect { ApplicationRecord.sticking.stick(:user, 100) }
          .to change { described_class.get_wal_for(key) }.from(nil).to(wal)

        expect(described_class).to receive(:del_wal_for)
          .with(key).and_call_original

        expect(ApplicationRecord.load_balancer).to receive(:select_up_to_date_host)
          .with(wal).and_return(Gitlab::Database::LoadBalancing::LoadBalancer::ALL_CAUGHT_UP)

        expect { ApplicationRecord.sticking.find_caught_up_replica(:user, 100) }
          .to change { described_class.get_wal_for(key) }.from(wal).to(nil)
      end

      describe '.set_wal_for' do
        it 'does get latest set value' do
          expect { described_class.set_wal_for(key, wal, ex: 30) }
            .to change { described_class.get_wal_for(key) }.from(nil).to(wal)
        end
      end

      describe '.del_wal_for' do
        it 'does delete set value' do
          described_class.set_wal_for(key, wal, ex: 30)

          expect { described_class.del_wal_for(key) }
            .to change { described_class.get_wal_for(key) }.from(wal).to(nil)
        end
      end
    end

    describe '.track_exception' do
      it 'forwards exception to ErrorTracking' do
        expect(Gitlab::ErrorTracking).to receive(:track_exception)
          .with(Gitlab::Utils::ConcurrentRubyThreadIsUsedError)

        Gitlab::Utils.restrict_within_concurrent_ruby do
          expect { ApplicationRecord.connection.execute("SELECT 1") }
            .to raise_error(Gitlab::Utils::ConcurrentRubyThreadIsUsedError)
        end
      end
    end
  end
end
