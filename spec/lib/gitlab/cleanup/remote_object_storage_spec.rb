# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Cleanup::RemoteObjectStorage, feature_category: :geo_replication do
  describe '#query_for_row_tracking_the_file' do
    it 'raises NotImplementedError if not overridden' do
      expect do
        described_class.new(:artifacts, nil)
          .send(:query_for_row_tracking_the_file, 'path')
      end.to raise_error(NotImplementedError)
    end
  end

  describe '#expected_file_path_format_regexp' do
    it 'raises NotImplementedError if not overridden' do
      expect do
        described_class.new(:artifacts, nil).send(:expected_file_path_format_regexp)
      end.to raise_error(NotImplementedError)
    end
  end
end
