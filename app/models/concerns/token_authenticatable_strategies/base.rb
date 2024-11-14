# frozen_string_literal: true

module TokenAuthenticatableStrategies
  class Base
    RANDOM_BYTES_LENGTH = 16
    BASE64_PAYLOAD_LENGTH_HOLDER_BYTES = 2
    CRC_BYTES = 7
    VALID_ROUTING_KEYS = %i[c g o p u].freeze
    MAXIMUM_SIZE_OF_ROUTING_PAYLOAD = 159
    DEFAULT_ROUTING_PAYLOAD_HASH =
      {
        c: ->(_) { Settings.cell[:id] }
      }.freeze

    attr_reader :klass, :token_field, :expires_at_field, :options

    def self.random_bytes(length)
      SecureRandom.random_bytes(length)
    end

    def initialize(klass, token_field, options)
      @klass = klass
      @token_field = token_field
      @expires_at_field = "#{token_field}_expires_at"
      @options = options
    end

    def find_token_authenticatable(token_owner_record, unscoped = false)
      raise NotImplementedError
    end

    def get_token(token_owner_record)
      raise NotImplementedError
    end

    def set_token(token_owner_record, token)
      raise NotImplementedError
    end

    def token_fields
      result = [token_field]

      result << @expires_at_field if expirable?

      result
    end

    # The expires_at field is not considered sensitive
    def sensitive_fields
      token_fields - [@expires_at_field]
    end

    def ensure_token(token_owner_record)
      write_new_token(token_owner_record) unless token_set?(token_owner_record)
      get_token(token_owner_record)
    end

    # Returns a token, but only saves when the database is in read & write mode
    def ensure_token!(token_owner_record)
      reset_token!(token_owner_record) unless token_set?(token_owner_record)
      get_token(token_owner_record)
    end

    # Resets the token, but only saves when the database is in read & write mode
    def reset_token!(token_owner_record)
      write_new_token(token_owner_record)
      token_owner_record.save! if Gitlab::Database.read_write?
    end

    def expires_at(token_owner_record)
      token_owner_record.read_attribute(@expires_at_field)
    end

    def expired?(token_owner_record)
      return false unless expirable? && token_expiration_enforced?

      exp = expires_at(token_owner_record)
      !!exp && exp.past?
    end

    def expirable?
      !!@options[:expires_at]
    end

    def token_with_expiration(token_owner_record)
      API::Support::TokenWithExpiration.new(self, token_owner_record)
    end

    def self.fabricate(model, field, options)
      if options[:digest] && options[:encrypted]
        raise ArgumentError, _('Incompatible options set!')
      end

      if options[:digest]
        TokenAuthenticatableStrategies::Digest.new(model, field, options)
      elsif options[:encrypted]
        TokenAuthenticatableStrategies::Encrypted.new(model, field, options)
      else
        TokenAuthenticatableStrategies::Insecure.new(model, field, options)
      end
    end

    private

    # If a `format_with_prefix` option is provided, it applies and returns the formatted token.
    # Otherwise, default implementation returns the token as-is
    def prefix_for(token_owner_record)
      case prefix_option = options[:format_with_prefix]
      when nil
        nil
      when Symbol
        token_owner_record.send(prefix_option) # rubocop:disable GitlabSecurity/PublicSend
      else
        raise NotImplementedError
      end
    end

    def write_new_token(token_owner_record)
      new_token = generate_available_token(token_owner_record)
      set_token(token_owner_record, new_token)

      if expirable?
        token_owner_record[@expires_at_field] = @options[:expires_at].to_proc.call(token_owner_record)
      end
    end

    def unique
      @options.fetch(:unique, true)
    end

    def generate_available_token(token_owner_record)
      loop do
        token = generate_token(token_owner_record)
        break token unless unique && find_token_authenticatable(token, true)
      end
    end

    def generate_token(token_owner_record)
      if token_generator_proc
        "#{prefix_for(token_owner_record)}#{token_generator_proc.call}"
      # TODO: Make all tokens routable by default: https://gitlab.com/gitlab-org/gitlab/-/issues/500016
      elsif generate_routable_token?(token_owner_record)
        generate_routable_token(routing_payload_proc, token_owner_record)
      else
        "#{prefix_for(token_owner_record)}#{Devise.friendly_token}"
      end
    end

    def generate_routable_token?(token_owner_record)
      return false unless @options[:routable_token]

      return routing_condition_proc.call(token_owner_record) if routing_condition_proc && routing_payload_proc

      true
    end

    def token_generator_proc
      @options[:token_generator]
    end

    def routing_condition_proc
      @options.dig(:routable_token, :if)
    end

    def routing_payload_proc
      @options.dig(:routable_token, :payload) || @options[:routable_token]
    end

    def generate_routable_token(routing_payload, token_owner_record)
      check_routing_keys!(routing_payload)

      routing_hash = routing_payload
        .merge(DEFAULT_ROUTING_PAYLOAD_HASH)
        .transform_values do |generator|
          value = generator.call(token_owner_record)
          value.is_a?(Integer) ? value.to_s(36) : value
        end.compact_blank.sort

      routing_payload = routing_hash.map { |k, v| "#{k}:#{v}" }.join("\n")
      check_size_of_routing_payload!(routing_payload)

      random_bytes = self.class.random_bytes(RANDOM_BYTES_LENGTH)
      base64_payload = Base64.urlsafe_encode64("#{routing_payload}#{random_bytes}#{[random_bytes.size].pack('C')}", padding: false)
      base64_payload_length = base64_payload.size.to_s(36).rjust(BASE64_PAYLOAD_LENGTH_HOLDER_BYTES, '0')
      checksummable_payload = "#{prefix_for(token_owner_record)}#{base64_payload}.#{base64_payload_length}"
      crc = Zlib.crc32(checksummable_payload).to_s(36).rjust(CRC_BYTES, '0')

      "#{checksummable_payload}#{crc}"
    end

    def check_routing_keys!(routing_payload)
      invalid_keys = routing_payload.keys - VALID_ROUTING_KEYS
      return if invalid_keys.empty?

      raise ArgumentError,
        "Invalid routing keys: #{invalid_keys.map(&:inspect).join(', ')}. " \
          "Valid routing keys are: #{VALID_ROUTING_KEYS.map(&:inspect).join(', ')}."
    end

    def check_size_of_routing_payload!(routing_payload)
      return if routing_payload.size <= MAXIMUM_SIZE_OF_ROUTING_PAYLOAD

      raise ArgumentError,
        "Routing payload is too big: #{routing_payload.size}. " \
          "Maximum size is #{MAXIMUM_SIZE_OF_ROUTING_PAYLOAD}."
    end

    def relation(unscoped)
      unscoped ? @klass.unscoped : @klass.where(not_expired)
    end

    def token_set?(token_owner_record)
      raise NotImplementedError
    end

    def token_expiration_enforced?
      return true unless @options[:expiration_enforced?]

      @options[:expiration_enforced?].to_proc.call(@klass)
    end

    def not_expired
      Arel.sql("#{@expires_at_field} IS NULL OR #{@expires_at_field} >= NOW()") if expirable? && token_expiration_enforced?
    end
  end
end
