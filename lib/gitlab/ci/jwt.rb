# frozen_string_literal: true

module Gitlab
  module Ci
    class Jwt < BaseJwt
      extend ::Gitlab::Utils::Override

      DEFAULT_EXPIRE_TIME = 60 * 5

      def self.for_build(build)
        self.new(build, ttl: build.metadata_timeout).encoded
      end

      def initialize(build, ttl:)
        super(project: build.project, user: build.user)

        @build = build
        @ttl = ttl
      end

      private

      attr_reader :build, :ttl

      delegate :pipeline, :runner, to: :build
      delegate :source_ref, :source_ref_path, to: :pipeline

      override :subject
      def subject
        "job_#{build.id}"
      end

      override :expire_time
      def expire_time
        issued_at + (ttl || DEFAULT_EXPIRE_TIME)
      end

      def custom_claims
        fields = super.merge(
          pipeline_id: pipeline.id.to_s,
          pipeline_source: pipeline.source.to_s,
          job_id: build.id.to_s,
          ref: source_ref,
          ref_type: ref_type,
          ref_path: source_ref_path,
          ref_protected: build.protected.to_s
        )

        direct_groups = user&.first_group_paths
        fields[:groups_direct] = direct_groups if direct_groups

        if environment.present?
          fields.merge!(
            environment: environment.name,
            environment_protected: environment_protected?.to_s,
            deployment_tier: build.environment_tier,
            environment_action: build.environment_action
          )
        end

        fields
      end

      def ref_type
        ::Ci::BuildRunnerPresenter.new(build).ref_type
      end

      def environment
        build.persisted_environment
      end

      def environment_protected?
        false # Overridden in EE
      end

      override :issuer
      def issuer
        Settings.gitlab.host
      end
    end
  end
end

Gitlab::Ci::Jwt.prepend_mod_with('Gitlab::Ci::Jwt')
