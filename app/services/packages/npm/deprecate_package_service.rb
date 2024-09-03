# frozen_string_literal: true

module Packages
  module Npm
    class DeprecatePackageService < BaseService
      Deprecated = Struct.new(:package_id, :message, :new_metadatum)
      BATCH_SIZE = 50

      def initialize(project, params)
        super(project, nil, params)
        @enqueue_metadata_cache_worker = false
      end

      def execute(async: false)
        return ::Packages::Npm::DeprecatePackageWorker.perform_async(project.id, params) if async

        packages.select(:id, :version, :package_type).each_batch(of: BATCH_SIZE) do |relation|
          deprecated_metadatum = handle_batch(relation)
          update_or_create_metadatum(deprecated_metadatum)
        end

        if enqueue_metadata_cache_worker
          ::Packages::Npm::CreateMetadataCacheWorker.perform_async(project.id, params['package_name'])
        end

        ServiceResponse.success
      end

      private

      attr_accessor :enqueue_metadata_cache_worker

      def packages
        ::Packages::Npm::PackageFinder
          .new(params['package_name'], project: project)
          .execute
      end

      def handle_batch(relation)
        relation
          .preload_npm_metadatum
          .filter_map { |package| deprecate(package) }
      end

      def deprecate(package)
        package_json = params.dig('versions', package.version)
        deprecation_message = package_json&.dig('deprecated')
        return if deprecation_message.nil?

        npm_metadatum = package.npm_metadatum || package.build_npm_metadatum(package_json: package_json)
        return if npm_metadatum.persisted? && identical?(npm_metadatum.package_json['deprecated'], deprecation_message)

        Deprecated.new.tap do |deprecated|
          if npm_metadatum.persisted?
            deprecated.package_id = package.id
            deprecated.message = deprecation_message
          elsif npm_metadatum.valid?
            deprecated.new_metadatum = npm_metadatum.attributes
          end
        end
      end

      def identical?(package_json_deprecated, deprecation_message)
        package_json_deprecated == deprecation_message ||
          (package_json_deprecated.nil? && deprecation_message.empty?)
      end

      def update_or_create_metadatum(deprecated_metadatum)
        return if deprecated_metadatum.empty?

        to_update, to_create = deprecated_metadatum.partition(&:message)

        if to_update.any?
          ::Packages::Npm::Metadatum
            .package_id_in(to_update.map(&:package_id))
            .update_all(update_clause(to_update.first.message))
        end

        ::Packages::Npm::Metadatum.insert_all(to_create.map(&:new_metadatum), returning: false) if to_create.any?

        self.enqueue_metadata_cache_worker = true if to_update.any? || to_create.any?
      end

      def update_clause(deprecation_message)
        if deprecation_message.empty?
          "package_json = package_json - 'deprecated'"
        else
          ["package_json = jsonb_set(package_json, '{deprecated}', ?)", deprecation_message.to_json]
        end
      end
    end
  end
end
