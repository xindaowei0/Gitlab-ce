# frozen_string_literal: true
require 'spec_helper'
require Rails.root.join('db/importers/common_metrics_importer.rb')

describe 'Metrics rendering', :js, :use_clean_rails_memory_store_caching do
  include PrometheusHelpers

  let(:user) { create(:user) }
  let(:project) { create(:prometheus_project) }
  let(:pipeline) { create(:ci_pipeline, project: project) }
  let(:build) { create(:ci_build, pipeline: pipeline) }
  let(:environment) { create(:environment, project: project) }
  let(:current_time) { Time.now.utc }

  before do
    ::Importers::CommonMetricsImporter.new.execute
    configure_host
    project.add_developer(user)
    create(:deployment, environment: environment, deployable: build)
    stub_any_prometheus_request_with_response

    sign_in(user)
  end

  around do |example|
    Timecop.freeze(current_time) { example.run }
  end

  context 'with deployments and related deployable present' do
    it 'shows embedded metrics' do
      description = metrics_project_environment_url(project, environment)

      project = create(:project, :public)
      issue = create(:issue, project: project, description: description)

      visit project_issue_path(project, issue)

      expect(page).to have_css('div.prometheus-graph')
    end
  end

  def configure_host
    host = 'http://127.0.0.1'

    # Ensure we create a metrics url with the right host.
    # Configure host for route helpers in specs (also updates root_url):
    default_url_options[:host] = host

    # Ensure we create a metrics dashboard url with the right host.
    # Configure host for route helpers in app:
    Rails.application.routes.default_url_options[:host] = host

    # Ensure we identify urls with the appropriate host.
    # Configure host to include port in app:
    Gitlab.config.gitlab[:url] = root_url.chomp('/')
  end
end
