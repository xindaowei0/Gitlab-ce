# frozen_string_literal: true

module ParameterFilters
  class SamlResponse
    def self.call(value)
      return unless value.presence

      raw_response = if Base64.decode64(value).scan(/[^[:ascii:]]/).count == 0
                       Base64.decode64(value)
                     else
                       value
                     end

      response = Nokogiri::XML(raw_response) do |config|
        config.options = Nokogiri::XML::ParseOptions::NOENT | Nokogiri::XML::ParseOptions::NONET
      end

      response.at_xpath('/samlp:Response[string-length(@IssueInstant) > 0]')['IssueInstant'] = 'REDACTED'
      response.at_xpath('/samlp:Response/saml:Assertion[string-length(@IssueInstant) > 0]')['IssueInstant'] =
        'REDACTED'

      response.at_xpath('/samlp:Response/saml:Assertion/saml:Conditions/@NotBefore').value = 'REDACTED'

      response.at_xpath('/samlp:Response/saml:Assertion/saml:Conditions/@NotOnOrAfter').value = 'REDACTED'
      response.at_xpath('/samlp:Response/saml:Assertion/saml:AuthnStatement/@AuthnInstant').value =
        'REDACTED'

      response.at_xpath('/samlp:Response/saml:Assertion/saml:AuthnStatement/@SessionNotOnOrAfter').value =
        'REDACTED'

      response.to_xml

    rescue Nokogiri::XML::SyntaxError
      'REDACTED'
    end
  end
end
