require 'spec_helper'

describe Projects::RawController, '(JavaScript fixtures)', type: :controller do
  include JavaScriptFixturesHelpers

  let(:namespace) { create(:namespace, name: 'frontend-fixtures' )}
  let(:project) { create(:project, :repository, namespace: namespace, path: 'raw-project') }

  before(:all) do
    clean_frontend_fixtures('blob/balsamiq/')
    clean_frontend_fixtures('blob/notebook/')
    clean_frontend_fixtures('blob/pdf/')
  end

  after do
    remove_repository(project)
  end

  it 'blob/balsamiq/test.bmpr' do |example|
    get_raw_file('b89b56d79', 'files/images/balsamiq.bmpr')

    store_frontend_fixture(response, example.description)
  end

  it 'blob/notebook/basic.json' do |example|
    get_raw_file('6d85bb69', 'files/ipython/basic.ipynb')

    store_frontend_fixture(response, example.description)
  end

  it 'blob/notebook/worksheets.json' do |example|
    get_raw_file('6d85bb69', 'files/ipython/worksheets.ipynb')

    store_frontend_fixture(response, example.description)
  end

  it 'blob/notebook/math.json' do |example|
    get_raw_file('93ee732', 'files/ipython/math.ipynb')

    store_frontend_fixture(response, example.description)
  end

  it 'blob/pdf/test.pdf' do |example|
    get_raw_file('e774ebd33', 'files/pdf/test.pdf')

    store_frontend_fixture(response, example.description)
  end

  private

  def get_raw_file(sha, path)
    filepath = "#{sha}/#{path}"
    get(:show,
        params: {
            namespace_id: project.namespace,
            project_id: project,
            id: filepath
        })
    expect(response).to have_gitlab_http_status(200)
  end
end
