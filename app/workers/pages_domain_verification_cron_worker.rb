# frozen_string_literal: true

class PagesDomainVerificationCronWorker
  include ApplicationWorker
  include CronjobQueue

  def perform
    remove_disabled_domains

    PagesDomain.needs_verification.find_each do |domain|
      PagesDomainVerificationWorker.perform_async(domain.id)
    end
  end

  private

  def remove_disabled_domains
    return unless Feature.enabled?(:remove_disabled_domains)

    PagesDomain.for_removal.each do |domain|
      begin
        domain.destroy!
      rescue => e
        Raven.capture_exception(e)
      end
    end
  end
end
