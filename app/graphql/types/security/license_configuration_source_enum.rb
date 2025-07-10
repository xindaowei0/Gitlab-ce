# frozen_string_literal: true

module Types
  module Security
    class LicenseConfigurationSourceEnum < BaseEnum
      graphql_name 'SecurityLicenseConfigurationSource'

      value 'CYCLONEDX', value: 'cyclonedx', description: 'CycloneDX as the source of license information.'
      value 'PMDB', value: 'pmdb', description: 'PMDB as the source of license information.'
    end
  end
end
