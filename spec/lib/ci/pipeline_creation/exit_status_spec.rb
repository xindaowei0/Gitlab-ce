# frozen_string_literal: true

require 'fast_spec_helper'

RSpec.describe Ci::PipelineCreation::ExitStatus, feature_category: :pipeline_composition do
  subject(:status) { described_class.new }

  describe 'initial state' do
    it do
      is_expected.to be_draft
    end
  end

  describe '#failed!' do
    it do
      expect(status).to be_draft

      status.failed!

      expect(status).to be_failed
    end
  end

  describe '#skipped!' do
    it do
      expect(status).to be_draft

      status.skipped!

      expect(status).to be_skipped
    end
  end
end
