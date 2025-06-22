# frozen_string_literal: true

module Organizations
  class DuoCatalogServerVersionsController < Organizations::ApplicationController
    before_action :authorize_read_organization!
    before_action :set_server
    before_action :set_version, only: [:show, :edit, :update, :destroy]

    def index
      @versions = @server.versions.order(release_date: :desc)
    end

    def show; end

    def new
      @version = @server.versions.build
    end

    def create
      @version = @server.versions.build(version_params)

      if @version.save
        redirect_to organization_duo_catalog_server_version_path(organization, @server, @version),
          notice: _('Catalog server version was successfully created.')
      else
        render :new
      end
    end

    def edit; end

    def update
      if @version.update(version_params)
        redirect_to organization_duo_catalog_server_version_path(organization, @server, @version),
          notice: _('Catalog server version was successfully updated.')
      else
        render :edit
      end
    end

    def destroy
      @version.destroy
      redirect_to organization_duo_catalog_server_versions_path(organization, @server),
        notice: _('Catalog server version was successfully deleted.')
    end

    private

    def set_server
      @server = DuoCatalogServer.find(params.permit(:duo_catalog_server_id)[:duo_catalog_server_id])
    end

    def set_version
      @version = @server.versions.find(params.permit(:id)[:id])
    end

    def version_params
      params.require(:duo_catalog_server_version).permit(:version_string, :release_date, :is_latest, :definition)
    end
  end
end
