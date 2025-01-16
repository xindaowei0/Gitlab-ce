# frozen_string_literal: true

module Packages
  class CreatePackageService < BaseService
    protected

    def find_or_create_package!(package_type, name: params[:name], version: params[:version])
      created = false
      # safe_find_or_create_by! was originally called here.
      # We merely switched to `find_or_create_by!`
      # rubocop: disable CodeReuse/ActiveRecord
      package = project
        .packages
        .with_package_type(package_type)
        .not_pending_destruction
        .find_or_create_by!(name: name, version: version) do |package|
          package.status = params[:status] if params[:status]
          package.creator = package_creator

          add_build_info(package)

          created = true
        end
      # rubocop: enable CodeReuse/ActiveRecord

      send_audit_event(package) if created

      package
    end

    def create_package!(package_type, attrs = {})
      package = project
          .packages
          .with_package_type(package_type)
          .create!(package_attrs(attrs)) do |package|
            add_build_info(package)
          end

      send_audit_event(package)

      package
    end

    def can_create_package?
      can?(current_user, :create_package, project)
    end

    def package_protected?(package_name:, package_type:)
      service_response =
        Packages::Protection::CheckRuleExistenceService.new(
          project: project,
          current_user: current_user,
          params: { package_name: package_name, package_type: package_type }
        ).execute

      raise ArgumentError, service_response.message if service_response.error?

      service_response[:protection_rule_exists?]
    end

    private

    def package_attrs(attrs)
      {
        creator: package_creator,
        name: params[:name],
        version: params[:version],
        status: params[:status]
      }.compact.merge(attrs)
    end

    def package_creator
      current_user if current_user.is_a?(User)
    end

    def add_build_info(package)
      if params[:build].present?
        package.build_infos.new(pipeline: params[:build].pipeline)
      end
    end

    def send_audit_event(package)
      # defined in EE
    end
  end
end

Packages::CreatePackageService.prepend_mod
