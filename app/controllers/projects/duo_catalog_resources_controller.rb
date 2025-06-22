# frozen_string_literal: true

module Projects
  class DuoCatalogResourcesController < Projects::ApplicationController
    # before_action :authorize_read_duo_catalog_resource!, only: [:index, :show]
    # before_action :authorize_create_duo_catalog_resource!, only: [:new, :create]
    # before_action :authorize_update_duo_catalog_resource!, only: [:edit, :update]
    # before_action :authorize_destroy_duo_catalog_resource!, only: [:destroy]
    # before_action :find_resource, only: [:show, :edit, :update, :destroy]

    feature_category :duo_catalog
    urgency :low

    def index
      Rails.logger.debug "DuoCatalogResourcesController#index"
      @resources = project.project_duo_catalog_resources
        .includes(duo_catalog_server_version: :duo_catalog_server)
        .order('duo_catalog_servers.server_name ASC, duo_catalog_server_versions.version_string ASC')
      
      respond_to do |format|
        format.html
        format.json { render json: @resources }
      end
    end

    def show
      respond_to do |format|
        format.html
        format.json { render json: @resource }
      end
    end

    def new
      @resource = project.project_duo_catalog_resources.new
      
      # Get all catalog servers for the organization with their latest versions
      @catalog_servers = DuoCatalogServer
        .includes(:versions)
        .where(organization_id: project.organization_id)
        .order('server_name ASC')
        
      # Get all server versions for form submission if needed
      @server_versions = DuoCatalogServerVersion.includes(:duo_catalog_server)
        .where(duo_catalog_server: { organization_id: project.organization_id })
        .order('duo_catalog_servers.server_name ASC, duo_catalog_server_versions.version_string ASC')
    end

    def create
      @resource = project.project_duo_catalog_resources.new(resource_params)

      if @resource.save
        redirect_to namespace_project_duo_catalog_resources_path(project.namespace, project), notice: _('Catalog resource was successfully added.')
      else
        @server_versions = DuoCatalogServerVersion.includes(:duo_catalog_server)
          .where(duo_catalog_server: { organization_id: project.organization_id })
          .order('duo_catalog_server.server_name ASC, duo_catalog_server_versions.version_string ASC')
        render :new
      end
    end

    def edit
      @server_versions = DuoCatalogServerVersion.includes(:duo_catalog_server)
        .where(duo_catalog_server: { organization_id: project.organization_id })
        .order('duo_catalog_server.server_name ASC, duo_catalog_server_versions.version_string ASC')
    end

    def update
      if @resource.update(resource_params)
        redirect_to namespace_project_duo_catalog_resource_path(project.namespace, project, @resource), notice: _('Catalog resource was successfully updated.')
      else
        @server_versions = DuoCatalogServerVersion.includes(:duo_catalog_server)
          .where(duo_catalog_server: { organization_id: project.organization_id })
          .order('duo_catalog_servers.server_name ASC, duo_catalog_server_versions.version_string ASC')
        render :edit
      end
    end

    def destroy
      @resource.destroy
      redirect_to namespace_project_duo_catalog_resources_path(project.namespace, project), notice: _('Catalog resource was successfully removed.')
    end

    private

    def find_resource
      @resource = project.project_duo_catalog_resources.find(params[:id])
    end

    def resource_params
      params.require(:project_duo_catalog_resource).permit(:duo_catalog_server_version_id, :configuration, :is_active)
    end

    def authorize_read_duo_catalog_resource!
      access_denied! unless can?(current_user, :read_duo_catalog_resource, project)
    end

    def authorize_create_duo_catalog_resource!
      access_denied! unless can?(current_user, :create_duo_catalog_resource, project)
    end

    def authorize_update_duo_catalog_resource!
      access_denied! unless can?(current_user, :update_duo_catalog_resource, project)
    end

    def authorize_destroy_duo_catalog_resource!
      access_denied! unless can?(current_user, :destroy_duo_catalog_resource, project)
    end
  end
end