# frozen_string_literal: true

module TokenAuthenticatableMatchers
  extend RSpec::Matchers::DSL

  ROUTING_PAYLOAD_REGEX =
    %r{
      (c:\w+\n)?
      o:\w+
      (\nu:\w+)?
    }mx

  ROUTABLE_TOKEN_REGEX =
    %r{
      \A
      ([\w\-]+){0,20}? # prefix
      [\w+\-]{27,300} # base64 payload
      \.
      [0-9a-z]{2} # base64 payload length holder
      [0-9a-z]{7} # crc
      \z
    }mx

  def encoded_token_payload(token_payload, encoding: :base64)
    encoding == :base64 ? Base64.urlsafe_encode64(token_payload, padding: false) : token_payload
  end

  def generate_routable_token(routing_payload, random_bytes:, prefix: '')
    base64_payload = Base64.urlsafe_encode64(
      "#{routing_payload}#{random_bytes}#{[random_bytes.size].pack('C')}", padding: false
    )
    base64_payload_length = base64_payload.size.to_s(36)
      .rjust(TokenAuthenticatableStrategies::Base::BASE64_PAYLOAD_LENGTH_HOLDER_BYTES, '0')
    checksummable_payload = "#{prefix}#{base64_payload}.#{base64_payload_length}"
    crc = Zlib.crc32(checksummable_payload).to_s(36).rjust(TokenAuthenticatableStrategies::Base::CRC_BYTES, '0')

    "#{checksummable_payload}#{crc}"
  end

  def decoded_token_payload(token, prefix: '')
    token.delete_prefix(prefix)
  end

  def decoded_random_bytes(token)
    base64_payload_length = base64_payload_length(token)
    payload = Base64.urlsafe_decode64(token[-10 - base64_payload_length, base64_payload_length])
    random_bytes_length = random_bytes_length(payload)

    payload[-random_bytes_length - 1, random_bytes_length]
  end

  def decoded_routing_payload(token)
    base64_payload_length = base64_payload_length(token)
    payload = Base64.urlsafe_decode64(token[-10 - base64_payload_length, base64_payload_length])

    payload[0, routing_payload_length(payload)]
  end

  def base64_payload_length(token)
    token[-9, 2].to_i(36)
  end

  def random_bytes_length(payload)
    payload[-1].unpack1("C")
  end

  def routing_payload_length(payload)
    payload.size - random_bytes_length(payload) - 1
  end

  def token_crc(token)
    token[-7, 7].to_i(36)
  end

  def full_token(payload, prefix: '')
    "#{prefix}#{payload}"
  end

  def digested_token(token)
    Gitlab::CryptoHelper.sha256(token)
  end

  matcher :be_a_token do
    match do |actual_token|
      @expected_token =
        if @routing_payload
          generate_routable_token(@routing_payload, random_bytes: @random_bytes.to_s, prefix: @prefix.to_s)
        else
          full_token(@payload, prefix: @prefix.to_s)
        end

      actual_token == expected_token
    end

    chain :with_payload do |payload|
      @payload = payload
    end

    chain :with_routing_payload do |routing_payload|
      @routing_payload = routing_payload
    end

    chain :and_random_bytes do |random_bytes|
      @random_bytes = random_bytes
    end

    chain :and_prefix do |prefix|
      @prefix = prefix
    end

    chain :and_encoding do |encoding|
      @encoding = encoding
    end

    failure_message do |actual_token|
      expectation_msg = "Expected token:\n#{expected_token}\n\n"
      expectation_msg << if @routing_payload
                           "Expected routing payload\n#{@routing_payload}\n" \
                             "got\n#{decoded_routing_payload(actual_token)}"
                         else
                           "Expected payload\n#{@routing_payload}\n" \
                             "got\n#{decoded_token_payload(actual_token, prefix: @prefix.to_s)}"
                         end
    end
  end

  matcher :be_a_digested_token do
    match do |actual_token_digest|
      @expected_token =
        if @routing_payload
          generate_routable_token(@routing_payload, random_bytes: @random_bytes.to_s, prefix: @prefix.to_s)
        else
          full_token(@payload, prefix: @prefix.to_s)
        end

      actual_token_digest == digested_token(@expected_token)
    end

    chain :with_payload do |payload|
      @payload = payload
    end

    chain :with_routing_payload do |routing_payload|
      @routing_payload = routing_payload
    end

    chain :and_random_bytes do |random_bytes|
      @random_bytes = random_bytes
    end

    chain :and_prefix do |prefix|
      @prefix = prefix
    end

    chain :and_encoding do |encoding|
      @encoding = encoding
    end

    failure_message do |actual_token_digest|
      "Expected token digest:\n#{digested_token(@expected_token)}\n\n" \
        "got\n#{actual_token_digest}"
    end
  end

  matcher :be_a_routable_token do
    match do |actual_token|
      result = actual_token.match?(ROUTABLE_TOKEN_REGEX)
      result &&=
        if @payload
          decoded_routing_payload(actual_token) == @payload
        else
          decoded_routing_payload(actual_token).match?(ROUTING_PAYLOAD_REGEX)
        end

      result && token_crc(actual_token) == Zlib.crc32(actual_token[...-7])
    end

    chain :with_payload do |payload|
      @payload = payload
    end

    chain :with_prefix do |prefix|
      @prefix = prefix
    end

    chain :and_prefix do |prefix|
      @prefix = prefix
    end

    failure_message do |actual_token|
      expectation_msg =
        "Expected\n#{actual_token}\nto match\n#{ROUTABLE_TOKEN_REGEX}\n" \
          "and #{token_crc(actual_token)} to equal #{Zlib.crc32(actual_token[...-7])}\n"
      expectation_msg << if @payload # rubocop:disable Cop/LineBreakAroundConditionalBlock: -- doesn't make sense here
                           "and\n#{decoded_routing_payload(actual_token)}\nto equal\n#{@payload}\n"
                         else
                           expectation_msg << "and\n#{decoded_routing_payload(actual_token)}\n" \
                             "to match\n#{ROUTING_PAYLOAD_REGEX}\n" \
                         end
    end
  end

  matcher :have_different_random_bytes_than do |second_token|
    match do |first_token|
      decoded_random_bytes(first_token) != decoded_random_bytes(second_token)
    end

    chain :with_prefix do |prefix|
      @prefix = prefix
    end

    failure_message do |first_token|
      "Expected\n\n#{decoded_random_bytes(first_token)}\n\n" \
        "not to equal\n\n#{decoded_random_bytes(second_token)}"
    end
  end
end
