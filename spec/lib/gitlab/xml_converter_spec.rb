# frozen_string_literal: true

require 'fast_spec_helper'

RSpec.describe ::Gitlab::XmlConverter, feature_category: :pipeline_composition do
  describe '#to_h' do
    let(:xml_data) { '<root><key>value</key></root>' }

    subject(:to_h) { described_class.new(xml_data).to_h }

    context "when the xml is valid" do
      let(:xml_data) { '<root><key>value</key></root>' }

      it "parses the xml with huge option" do
        expect(Nokogiri).to receive(:XML).and_wrap_original do |original_method, *args, &block|
          expect(block).to be(Proc.new(&:huge))
          original_method.call(*args, &block)
        end

        expect(to_h).to eq('root' => { 'key' => 'value' })
      end
    end

    context "when the xml is invalid" do
      let(:xml_data) { '<root><key>value</key>' }

      it "raises an error" do
        expect { to_h }.to raise_error(Nokogiri::XML::SyntaxError)
      end
    end
  end
end
