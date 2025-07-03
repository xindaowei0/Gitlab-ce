# frozen_string_literal: true

module Packages
  module TerraformModule
    class PackagePresenter
      def initialize(package)
        @package = package
      end

      def as_json(options = {})
        package.as_json(options.merge(include: :terraform_module_metadatum)).merge('package_files' => package_files)
      end

      private

      attr_reader :package

      def package_files
        package.installable_package_files.preload_pipelines_with_project.map do |package_file|
          package_file.as_json(include: :pipelines, methods: :download_path)
        end
      end
    end
  end
end
