# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Metrics::Lfs, feature_category: :source_code_management do
  describe '#record_update_objects' do
    it 'calls increment on update_objects_total metric' do
      expect(described_class::ErrorRate[:update_objects_total]).to receive(:increment).once

      described_class.record_update_objects
    end
  end

  describe '#record_update_objects_error' do
    it 'calls increment on update_objects_error_total metric' do
      expect(described_class::ErrorRate[:update_objects_error_total]).to receive(:increment).once

      described_class.record_update_objects_error
    end
  end

  describe '#record_check_objects' do
    it 'calls increment on objects_missing_total metric' do
      expect(described_class::ErrorRate[:check_objects_total]).to receive(:increment).once

      described_class.record_check_objects
    end
  end

  describe '#record_check_objects_error' do
    it 'calls increment on objects_missing_error_total metric' do
      expect(described_class::ErrorRate[:checks_objects_error_total]).to receive(:increment).once

      described_class.record_check_objects_error
    end
  end

  describe '#record_link_lfs_objects' do
    it 'calls increment on link_objects_total metric' do
      expect(described_class::ErrorRate[:link_objects_total]).to receive(:increment).once

      described_class.record_link_lfs_objects
    end
  end

  describe '#record_link_lfs_objects_error' do
    it 'calls increment on link_objects_error_total metric' do
      expect(described_class::ErrorRate[:link_objects_error_total]).to receive(:increment).once

      described_class.record_link_lfs_objects_error
    end
  end

  describe '#record_validate_oids_total' do
    it 'calls increment on validate_oids_total metric' do
      expect(described_class::ErrorRate[:validate_oids_total]).to receive(:increment).once

      described_class.record_validate_oids_total
    end
  end

  describe '#record_validate_oids_error_total' do
    it 'calls increment on validate_oids_error_total metric' do
      expect(described_class::ErrorRate[:validate_oids_error_total]).to receive(:increment).once

      described_class.record_validate_oids_error_total
    end
  end
end
