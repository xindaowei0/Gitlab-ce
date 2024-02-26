# frozen_string_literal: true

module Organizations
  class OrganizationsController < ApplicationController
    include PreviewMarkdown
    include FiltersEvents

    feature_category :cell

    before_action :event_filter, only: [:activity]

    skip_before_action :authenticate_user!, only: [:activity, :show, :groups_and_projects]

    urgency :low, [:activity]

    def index; end

    def new
      authorize_create_organization!
    end

    def show
      authorize_read_organization!
    end

    def activity
      authorize_read_organization!

      respond_to do |format|
        format.html
        format.json do
          load_events
          @events = @events.select { |event| event.visible_to_user?(current_user) }
          pager_json('events/_events', @events.count)
        end
      end
    end

    def groups_and_projects
      authorize_read_organization!
    end

    def users
      authorize_read_organization_user!
    end

    private

    def load_events
      @events = EventCollection.new(
        organization.projects,
        offset: params[:offset].to_i,
        filter: event_filter,
        groups: organization.groups
      ).to_a.map(&:present)

      Events::RenderService.new(current_user).execute(@events)
    end
  end
end
