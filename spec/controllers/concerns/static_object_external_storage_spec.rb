# frozen_string_literal: true

require 'spec_helper'

describe StaticObjectExternalStorage do
  controller(ActionController::Base) do
    include StaticObjectExternalStorage

    before_action :redirect_to_external_storage, unless: :external_storage_request?

    attr_accessor :project

    def index
      head :ok
    end

    def current_user
      Struct.new(:static_object_token).new('hunter1')
    end
  end

  def do_request
    get :index
  end

  context 'when external storage is not configured' do
    it 'calls the action normally' do
      expect(Gitlab::CurrentSettings.static_objects_external_storage_url).to be_blank

      do_request

      expect(response).to have_gitlab_http_status(200)
    end
  end

  context 'when external storage is configured' do
    before do
      allow_any_instance_of(ApplicationSetting).to receive(:static_objects_external_storage_url).and_return('http://cdn.gitlab.com')
      allow_any_instance_of(ApplicationSetting).to receive(:static_objects_external_storage_auth_token).and_return('letmein')
    end

    context 'when external storage token is empty' do
      context 'when project is public' do
        it 'redirects to external storage URL without adding a token parameter' do
          controller.project = create(:project, :public)

          do_request

          expect(response).to redirect_to('http://cdn.gitlab.com/anonymous')
        end
      end

      context 'when project is not public' do
        it 'redirects to external storage URL a token parameter added' do
          controller.project = create(:project, :private)

          do_request

          expect(response).to redirect_to('http://cdn.gitlab.com/anonymous?token=hunter1')
        end
      end
    end

    context 'when external storage token is present' do
      it 'calls the action normally' do
        request.headers['X-Gitlab-External-Storage-Token'] = 'letmein'
        do_request

        expect(response).to have_gitlab_http_status(200)
      end
    end
  end
end
