# frozen_string_literal: true

module Types
  module Pages
    class PagesDomain < BaseObject
      graphql_name 'PagesDomain'
      description 'Represents a Pages domain.'

      authorize :read_pages_domains

      field :auto_ssl_enabled, GraphQL::Types::Boolean, null: true,
        description: 'Whether SSL is enabled for the domain.'
      field :auto_ssl_failed, GraphQL::Types::Boolean, null: true, # rubocop:disable GraphQL/ExtractType -- This is a boolean field
        description: 'Whether AutoSSL failed.'
      field :certificate, GraphQL::Types::String, null: true,
        description: 'Certificate for the domain.'
      field :certificate_source, Types::Pages::CertificateSourceEnum, null: true,
        description: 'Source of the certificate.'
      field :certificate_valid_not_after, GraphQL::Types::ISO8601DateTime, null: true,
        description: 'Expiration time of the certificate for the domain.'
      field :certificate_valid_not_before, GraphQL::Types::ISO8601DateTime, null: true, # rubocop:disable GraphQL/ExtractType -- This is a boolean field
        description: 'Date and time when the certificate validity begins.'
      field :domain, GraphQL::Types::String, null: true,
        description: 'Domain name.'
      field :enabled_until, GraphQL::Types::ISO8601DateTime, null: true,
        description: 'Time until the domain is enabled.'
      field :id, GraphQL::Types::ID, null: false,
        description: 'ID of the Pages domain.'
      field :remove_at, GraphQL::Types::ISO8601DateTime, null: true,
        description: 'Time the domain will be removed.'
      field :verified_at, GraphQL::Types::ISO8601DateTime, null: true,
        description: 'Time the domain was verified.'
      field :wildcard, GraphQL::Types::Boolean, null: true,
        description: 'Whether the domain is a wildcard.'
    end
  end
end
