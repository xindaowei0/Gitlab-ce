# frozen_string_literal: true

module Packages
  module Conan
    class PackageFilesFinder
      def initialize(package, params = {})
        @package = package
        @params = params
      end

      def execute
        package_files = find_by_conan_file_type(base)
        package_files = find_by_recipe_revision(package_files)
        find_by_package_revision(package_files)
      end

      private

      attr_reader :package, :params

      def base
        package.package_files
      end

      def find_by_conan_file_type(files)
        return files unless params[:conan_file_type]

        files.with_conan_file_type(params[:conan_file_type])
      end

      def find_by_recipe_revision(files)
        return files unless params[:recipe_revision]

        files.with_recipe_revision(params[:recipe_revision])
      end

      def find_by_package_revision(files)
        return files unless params[:package_revision]

        files.with_package_revision(params[:package_revision])
      end
    end
  end
end
