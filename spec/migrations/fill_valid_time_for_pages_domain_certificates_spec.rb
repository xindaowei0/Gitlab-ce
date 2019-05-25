require 'spec_helper'
require Rails.root.join('db', 'migrate', '20190524073827_fill_valid_time_for_pages_domain_certificates.rb')

describe FillValidTimeForPagesDomainCertificates, :migration do
  describe '#up' do
    let(:certificate) do
      '-----BEGIN CERTIFICATE-----
MIICGzCCAYSgAwIBAgIBATANBgkqhkiG9w0BAQUFADAbMRkwFwYDVQQDExB0ZXN0
LWNlcnRpZmljYXRlMB4XDTE2MDIxMjE0MzIwMFoXDTIwMDQxMjE0MzIwMFowGzEZ
MBcGA1UEAxMQdGVzdC1jZXJ0aWZpY2F0ZTCBnzANBgkqhkiG9w0BAQEFAAOBjQAw
gYkCgYEApL4J9L0ZxFJ1hI1LPIflAlAGvm6ZEvoT4qKU5Xf2JgU7/2geNR1qlNFa
SvCc08Knupp5yTgmvyK/Xi09U0N82vvp4Zvr/diSc4A/RA6Mta6egLySNT438kdT
nY2tR5feoTLwQpX0t4IMlwGQGT5h6Of2fKmDxzuwuyffcIHqLdsCAwEAAaNvMG0w
DAYDVR0TAQH/BAIwADAdBgNVHQ4EFgQUxl9WSxBprB0z0ibJs3rXEk0+95AwCwYD
VR0PBAQDAgXgMBEGCWCGSAGG+EIBAQQEAwIGQDAeBglghkgBhvhCAQ0EERYPeGNh
IGNlcnRpZmljYXRlMA0GCSqGSIb3DQEBBQUAA4GBAGC4T8SlFHK0yPSa+idGLQFQ
joZp2JHYvNlTPkRJ/J4TcXxBTJmArcQgTIuNoBtC+0A/SwdK4MfTCUY4vNWNdese
5A4K65Nb7Oh1AdQieTBHNXXCdyFsva9/ScfQGEl7p55a52jOPs0StPd7g64uvjlg
YHi2yesCrOvVXt+lgPTd
-----END CERTIFICATE-----'
    end

    let(:domains) { table(:pages_domains) }

    let!(:domain_without_certificate) do
      domains.create!(
        domain: "without.example.com",
        verification_code: "123"
      )
    end

    # most of the domains in current database have empty string as certificate
    let!(:domain_with_empty_string) do
      domains.create!(
        domain: "empty.example.com",
        verification_code: "123",
        certificate: ""
      )
    end

    let!(:domain_with_certificate) do
      domains.create!(
        domain: "with.example.com",
        verification_code: "123",
        certificate: certificate
      )
    end

    it 'sets validity time for certificate' do
      described_class.new.up

      domain_with_certificate.reload
      expect(domain_with_certificate.certificate_valid_not_before)
        .to be_like_time(Time.parse("2016-02-12 14:32:00 UTC"))
      expect(domain_with_certificate.certificate_valid_not_before)
        .to be_like_time(Time.parse("2020-04-12 14:32:00 UTC"))
    end

    # it 'creates routes for projects without a route' do
    #   namespace = namespaces.create!(name: 'GitLab', path: 'gitlab')

    #   routes.create!(
    #     path: 'gitlab',
    #     source_type: 'Namespace',
    #     source_id: namespace.id
    #   )

    #   project = projects.create!(
    #     name: 'GitLab CE',
    #     path: 'gitlab-ce',
    #     namespace_id: namespace.id
    #   )

    #   described_class.new.up

    #   route = routes.where(source_type: 'Project').take

    #   expect(route.source_id).to eq(project.id)
    #   expect(route.path).to eq("gitlab/gitlab-ce-#{project.id}")
    # end

    # it 'creates routes for namespaces without a route' do
    #   namespace = namespaces.create!(name: 'GitLab', path: 'gitlab')

    #   described_class.new.up

    #   route = routes.where(source_type: 'Namespace').take

    #   expect(route.source_id).to eq(namespace.id)
    #   expect(route.path).to eq("gitlab-#{namespace.id}")
    # end

    # it 'does not create routes for namespaces that already have a route' do
    #   namespace = namespaces.create!(name: 'GitLab', path: 'gitlab')

    #   routes.create!(
    #     path: 'gitlab',
    #     source_type: 'Namespace',
    #     source_id: namespace.id
    #   )

    #   described_class.new.up

    #   expect(routes.count).to eq(1)
    # end

    # it 'does not create routes for projects that already have a route' do
    #   namespace = namespaces.create!(name: 'GitLab', path: 'gitlab')

    #   routes.create!(
    #     path: 'gitlab',
    #     source_type: 'Namespace',
    #     source_id: namespace.id
    #   )

    #   project = projects.create!(
    #     name: 'GitLab CE',
    #     path: 'gitlab-ce',
    #     namespace_id: namespace.id
    #   )

    #   routes.create!(
    #     path: 'gitlab/gitlab-ce',
    #     source_type: 'Project',
    #     source_id: project.id
    #   )

    #   described_class.new.up

    #   expect(routes.count).to eq(2)
    # end
  end
end
