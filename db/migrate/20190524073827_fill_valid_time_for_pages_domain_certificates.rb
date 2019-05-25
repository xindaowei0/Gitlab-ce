# frozen_string_literal: true

# See http://doc.gitlab.com/ce/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class FillValidTimeForPagesDomainCertificates < ActiveRecord::Migration[5.1]
  include Gitlab::Database::MigrationHelpers

  # Set this constant to true if this migration requires downtime.
  DOWNTIME = false

  # To disable transactions uncomment the following line and remove these
  # comments:
  disable_ddl_transaction!

  class PagesDomain < ActiveRecord::Base
    self.table_name = 'pages_domains'

    def set_certificate_validity_time
      # set nil, if certificate is nil
    end

    def x509
      return unless certificate

      @x509 ||= OpenSSL::X509::Certificate.new(certificate)
    rescue OpenSSL::X509::CertificateError
      nil
    end
  end

  def change
    PagesDomain.where.not(certificate: "").where(certificate_valid_not_before: nil).find_each do |domain|
      domain.update_columns(
        certificate_valid_not_before: domain.x509&.not_before,
        certificate_valid_not_after: x509&.not_after
      )
    end
  end
end
