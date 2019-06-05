require 'spec_helper'
require Rails.root.join('db', 'post_migrate', '20190524073827_schedule_fill_valid_time_for_pages_domain_certificates.rb')

describe ScheduleFillValidTimeForPagesDomainCertificates, :migration, :sidekiq do
  let(:migration_class) { described_class::MIGRATION }
  let(:migration_name)  { migration_class.to_s.demodulize }

  let(:domains_table) { table(:pages_domains) }

  let(:certificate) do
    File.read('spec/fixtures/passphrase_x509_certificate.crt')
  end

  before do
    domains_table.create!(id: 1, domain: "domain1.example.com", verification_code: "123")
    domains_table.create!(id: 2, domain: "domain2.example.com", verification_code: "123", certificate: '')
    domains_table.create!(id: 3, domain: "domain3.example.com", verification_code: "123", certificate: certificate)
    domains_table.create!(id: 4, domain: "domain4.example.com", verification_code: "123", certificate: certificate)
  end

  it 'correctly schedules background migrations' do
    Sidekiq::Testing.fake! do
      Timecop.freeze do
        migrate!

        expect(migration_name).to be_scheduled_delayed_migration(5.minutes, 3, 4)
        expect(BackgroundMigrationWorker.jobs.size).to eq(1)
      end
    end
  end

  it 'sets certificate valid_not_before/not_after' do
    perform_enqueued_jobs do
      migrate!

      domain = domains_table.find(3)
      expect(domain.certificate_valid_not_before)
        .to eq(Time.parse("2018-03-23 14:02:08 UTC"))
      expect(domain.certificate_valid_not_after)
        .to eq(Time.parse("2019-03-23 14:02:08 UTC"))
    end
  end
end
