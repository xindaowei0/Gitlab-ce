# frozen_string_literal: true

class PagesDomainSslRenewalWorker
  include ApplicationWorker

  def perform(domain_id)
    return if Gitlab::Database.read_only?

    domain = PagesDomain.find_by_id(domain_id)
    return unless domain&.enabled?
    return unless ::Gitlab::LetsEncrypt.enabled?(domain)

    ::PagesDomains::ObtainLetsEncryptCertificateService.new(domain).execute
  end
end
