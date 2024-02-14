# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ParameterFilters::SamlResponse, feature_category: :system_access do
  let(:mock_saml_response) { File.read('spec/fixtures/authentication/saml_response.xml') }

  describe "filter sensitive values" do
    let(:filtered_saml_response) do
      described_class.call(mock_saml_response)
    end

    it 'redacts sensitive xml attributes' do
      expect(mock_saml_response).to include('2014-07')
      expect(filtered_saml_response).to include('REDACTED')
      expect(filtered_saml_response).not_to include('2014-07')
    end

    it 'redacts entire response when parsing fails' do
      invalid_xml = +"<invalid-xml>"
      filtered_invalid_xml = described_class.call(invalid_xml)

      expect(filtered_invalid_xml).to eq('REDACTED')
    end

    it "decodes Base64 encoded SAMLResponse" do
      encoded_saml_response = Base64.strict_encode64(mock_saml_response)
      filtered_saml_response = described_class.call(encoded_saml_response)

      expect(filtered_saml_response).to include('REDACTED')
      expect(filtered_saml_response).not_to include('2014-07')
    end
  end
end
