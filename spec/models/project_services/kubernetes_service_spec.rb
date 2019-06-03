# frozen_string_literal: true

require 'spec_helper'

describe KubernetesService, :use_clean_rails_memory_store_caching do
  describe "#deprecation_message" do
    context "template" do
      let(:kubernetes_service) { build(:kubernetes_service) }

      it 'indicates the service is deprecated' do
        expect(kubernetes_service.deprecation_message).to match(/Kubernetes service integration has been deprecated/)
      end
    end

    context "project" do
      let(:project) { create(:project) }
      let(:kubernetes_service) { build(:kubernetes_service, project: project) }

      it 'indicates the service is deprecated' do
        expect(kubernetes_service.deprecation_message).to match(/Kubernetes service integration has been deprecated/)
      end

      context 'if the services is active' do
        it 'returns a message' do
          expect(kubernetes_service.deprecation_message).to match(/Your Kubernetes cluster information on this page is still editable/)
        end
      end

      context 'if the service is not active' do
        it 'returns a message' do
          kubernetes_service.update_attribute(:active, false)
          expect(kubernetes_service.deprecation_message).to match(/Fields on this page are now uneditable/)
        end
      end
    end
  end
end
