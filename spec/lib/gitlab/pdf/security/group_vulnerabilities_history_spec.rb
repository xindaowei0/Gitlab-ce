# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::PDF::Security::GroupVulnerabilitiesHistory, feature_category: :vulnerability_management do
  let(:pdf) { Prawn::Document.new }
  let(:data) do
    <<~SVG
    SVG
  end

  describe '.render' do
    subject(:render) { described_class.render(pdf, data: data) }

    let(:mock_instance) { instance_double(described_class) }

    before do
      allow(mock_instance).to receive(:render)
      allow(described_class).to receive(:new).and_return(mock_instance)
    end

    it 'creates a new instance and calls render on it' do
      render

      expect(described_class).to have_received(:new).with(pdf, data).once
      expect(mock_instance).to have_received(:render).exactly(:once)
    end
  end

  describe '#render' do
    subject(:render_chart) { described_class.render(pdf, data: data) }

    before do
      allow(pdf).to receive(:text_box).and_call_original
      allow(pdf).to receive(:svg).and_call_original
    end

    it 'includes expected text elements' do
      render_chart

      expect(pdf).to have_received(:text_box).with('Vulnerabilities History', any_args).once
      expect(pdf).to have_received(:text_box).with('May 17th to today', any_args).once

      expect(pdf).to have_received(:text_box).with('Critical', any_args).once
      expect(pdf).to have_received(:text_box).with('High', any_args).once
      expect(pdf).to have_received(:text_box).with('Medium', any_args).once
      expect(pdf).to have_received(:text_box).with('Low', any_args).once
    end

    it 'renders the SVG chart' do
      render_chart

      expect(pdf).to have_received(:svg).with(%r{<svg.*</svg>}, any_args).exactly(:once)
    end

    context 'when data is nil' do
      let(:svg_data) { nil }

      it 'returns :noop without rendering anything' do
        expect(render_chart).to eq(:noop)
        expect(pdf).not_to have_received(:svg)
        expect(pdf).not_to have_received(:text_box)
      end
    end

    context 'when data is blank' do
      let(:svg_data) { '' }

      it 'returns :noop without rendering anything' do
        expect(render_chart).to eq(:noop)
        expect(pdf).not_to have_received(:svg)
        expect(pdf).not_to have_received(:text_box)
      end
    end
  end
end
