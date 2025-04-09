# frozen_string_literal: true

module Types
  module Pages
    class CertificateSourceEnum < BaseEnum
      graphql_name 'CertificateSource'
      description 'Source from which a certificate originates.'

      value 'USER_PROVIDED', description: 'Certificate is provided by the user.'
      value 'GITLAB_PROVIDED', description: 'Certificate is provided by GitLab.'
    end
  end
end
