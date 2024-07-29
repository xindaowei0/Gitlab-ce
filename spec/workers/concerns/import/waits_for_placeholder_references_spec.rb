# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Import::WaitsForPlaceholderReferences, feature_category: :importers do
  let_it_be(:worker_class) do
    Class.new do
      def self.name
        'MyWorker'
      end

      include ApplicationWorker
      include Import::WaitsForPlaceholderReferences

      import_source :test_source
      import_uid -> { @uid }

      def perform
        @uid = 123

        pending_references?
      end
    end
  end

  it 'sets the import source' do
    expect(worker_class.get_import_source).to eq(:test_source)
  end

  it 'sets the import uid' do
    expect(worker_class.get_import_uid).to be_kind_of(Proc)
  end

  describe '#pending_references?', :clean_gitlab_redis_shared_state do
    subject(:pending_references) { worker_class.new.perform }

    it 'returns false if there are no pending references' do
      expect(pending_references).to eq(false)
    end

    it 'returns true if there is a pending reference' do
      add_reference(:test_source, 123)

      expect(pending_references).to eq(true)
    end

    it 'returns false if there is a pending reference for another import' do
      add_reference(:another_import_source, 123)
      add_reference(:test_source, 234)

      expect(pending_references).to eq(false)
    end

    def add_reference(import_source, import_uid)
      cache_key = Import::PlaceholderReferences.cache_key(import_source, import_uid)
      Gitlab::Cache::Import::Caching.set_add(cache_key, :a_reference)
    end
  end
end
