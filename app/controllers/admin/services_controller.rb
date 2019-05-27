# frozen_string_literal: true

class Admin::ServicesController < Admin::ApplicationController
  include ServiceParams

  before_action :service, only: [:edit, :update]

  def index
    @services = services_templates
  end

  def edit
    unless service.present?
      redirect_to admin_application_settings_services_path,
        alert: "Service is unknown or it doesn't exist"
    end
  end

  def update
    if service.update(service_params[:service])
      PropagateServiceTemplateWorker.perform_async(service.id) if service.active?

      redirect_to admin_application_settings_services_path,
        notice: 'Application settings saved successfully'
    else
      render :edit
    end
  end

  private

  def services_templates
    services_by_name = Service.available.template.group_by(&:to_param)
    Service.available_services_names.map do |service_name|
      service = services_by_name[service_name]&.first

      if service.nil?
        service_template = "#{service_name}_service".camelize.constantize
        service = service_template.template.create
      end

      service
    end
  end

  def service
    @service ||= Service.template.find_by_id(params[:id])
  end
end
