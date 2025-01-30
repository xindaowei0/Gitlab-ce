# frozen_string_literal: true

# Either define the `fake_credential_keys` array and credentials for these keys will be nillified,
# or define the `fake_credentials` to set credentials with values.
RSpec.shared_context 'with fake credentials' do
  let(:fake_credentials) { fake_credential_keys.index_with(nil) }

  around do |example|
    # We store Rails.application.credentials as a hash so that we can revert to the original
    # values after the example has run. Assigning Rails.application.credentials= directly doesn't work.
    original_credentials = Rails.application.credentials.to_h

    fake_credentials.each do |key, value|
      Rails.application.credentials.public_send(:"#{key}=", value)
    end

    example.run

    original_credentials.each do |key, value|
      Rails.application.credentials.public_send(:"#{key}=", value)
    end
  end
end
