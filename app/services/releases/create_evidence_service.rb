# frozen_string_literal: true

module Releases
  class CreateEvidenceService
    def initialize(release, pipeline: nil)
      @release = release
      @pipeline = pipeline
    end

    def execute
      evidence = release.evidences.build

      associate_packages_with_release

      summary = ::Evidences::EvidenceSerializer.new.represent(evidence, evidence_options) # rubocop: disable CodeReuse/Serializer
      evidence.summary = summary
      # TODO: fix the sha generation https://gitlab.com/groups/gitlab-org/-/epics/3683
      evidence.summary_sha = Gitlab::CryptoHelper.sha256(summary)

      evidence.save!
    end

    private

    attr_reader :release, :pipeline

    def evidence_options
      {}
    end

    def associate_packages_with_release
      packages = release.packages_by_version

      packages.each do |package|
        package_url = Gitlab::Routing.url_helpers.project_package_url(release.project, package)

        next if release.links.by_url(package_url).exists?

        release.links.create!(
          name: "#{package.name}-#{package.version}",
          url: package_url,
          link_type: 'package'
        )
      end
    end
  end
end

Releases::CreateEvidenceService.prepend_mod_with('Releases::CreateEvidenceService')
