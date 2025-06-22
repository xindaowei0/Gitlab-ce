# frozen_string_literal: true

module Organizations
  class DuoCatalogServersController < Organizations::ApplicationController
    before_action :authorize_read_organization!
    before_action :set_server, only: [:show, :edit, :update, :destroy]

    def index
      Rails.logger.debug "Organization in index: #{organization.inspect}"
      Rails.logger.debug "Params in index: #{params.inspect}"

      if organization.nil?
        Rails.logger.error "Organization is nil, cannot fetch servers"
        render_404 && return
      end

      @servers = DuoCatalogServer.where(organization: organization)
      
      # Handle search parameter
      if params[:search].present?
        search_term = "%#{params[:search]}%"
        @servers = @servers.where("server_name ILIKE ? OR description ILIKE ?", search_term, search_term)
      end
      
      # Handle sorting
      case params[:sort]
      when 'name_asc'
        @servers = @servers.order(server_name: :asc)
      when 'name_desc'
        @servers = @servers.order(server_name: :desc)
      when 'updated_desc'
        @servers = @servers.order(updated_at: :desc)
      else
        @servers = @servers.order(server_name: :asc)
      end
      
      # Handle filtering
      if params[:filter] == 'recent'
        @servers = @servers.where('created_at > ?', 30.days.ago)
      end
      
      Rails.logger.debug "Servers found: #{@servers.inspect}"
      
      # Handle AJAX requests for search
      respond_to do |format|
        format.html
        format.json { render json: @servers }
      end
    end

    def show
      @versions = @server.versions.order(release_date: :desc)
    end

    def new
      @server = DuoCatalogServer.new(organization: organization)
    end

    def create
      @server = DuoCatalogServer.new(server_params)
      @server.organization = organization

      if @server.save
        redirect_to organization_duo_catalog_server_path(organization, @server),
          notice: _('Catalog server was successfully created.')
      else
        render :new
      end
    end

    def edit; end

    def update
      if @server.update(server_params)
        redirect_to organization_duo_catalog_server_path(organization, @server),
          notice: _('Catalog server was successfully updated.')
      else
        render :edit
      end
    end

    def destroy
      @server.destroy
      redirect_to organization_duo_catalog_servers_path(organization),
        notice: _('Catalog server was successfully deleted.')
    end

    private

    def set_server
      @server = DuoCatalogServer.find(params.permit(:id)[:id])
    end

    def server_params
      params.require(:duo_catalog_server).permit(:server_name, :description, :repository, :type)
    end
  end
end
