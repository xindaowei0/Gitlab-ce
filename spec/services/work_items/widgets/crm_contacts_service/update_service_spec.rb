# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::Widgets::CrmContactsService::UpdateService, feature_category: :service_desk do
  include GraphqlHelpers

  let_it_be(:user) { create(:user) }
  let_it_be(:group) { create(:group, owners: user) }
  let_it_be(:project) { create(:project, group: group) }
  let_it_be(:work_item) { create(:work_item, project: project) }
  let_it_be(:contact) { create(:contact, group: group) }

  let(:default_params) { { contact_ids: [global_id_of(contact)] } }
  let(:params) { default_params }
  let(:widget) { work_item.widgets.find { |widget| widget.is_a?(WorkItems::Widgets::CrmContacts) } }
  let(:not_found_error) { 'No matching work item found. Make sure that you are adding a valid work item ID.' }

  shared_examples 'raises a WidgetError' do |message|
    it { expect { before_update_in_transaction }.to raise_error(described_class::WidgetError, message) }
  end

  shared_examples 'raises a WidgetError with message' do
    let(:message) { not_found_error }

    it { expect { before_update_in_transaction }.to raise_error(described_class::WidgetError, message) }
  end

  describe '#update' do
    subject(:before_update_in_transaction) do
      described_class.new(widget: widget, current_user: user).before_update_in_transaction(params: params)
    end

    context 'when contact_ids param missing' do
      let(:params) { {} }

      it_behaves_like 'raises a WidgetError', 'contact_ids parameter missing or not an array'
    end

    context 'when contact_ids is not an array' do
      let(:params) { { contact_ids: 'string' } }

      it_behaves_like 'raises a WidgetError', 'contact_ids parameter missing or not an array'
    end

    context 'when work item does not belong to a project' do
      let_it_be(:work_item) { create(:work_item, namespace: group) }

      it_behaves_like 'raises a WidgetError', 'Work item not supported'
    end

    context 'when CRM is disabled' do
      let_it_be(:work_item) { create(:work_item, project: create(:project, group: create(:group, :crm_disabled))) }

      it_behaves_like 'raises a WidgetError', 'Feature disabled'
    end

    context 'without permission' do
      let(:user) { create(:user) }

      it 'returns insufficient permissions error' do
        response = before_update_in_transaction

        expect(response.status).to eq(:error)
        expect(response.message).to eq(
          'You have insufficient permissions to set customer relations contacts for this issue'
        )
      end
    end

    context 'when everything is OK' do
      it 'updates the work item contacts' do
        response = before_update_in_transaction

        expect(response.status).to eq(:success)
        expect(work_item.customer_relations_contacts).to contain_exactly(contact)
      end
    end

    describe 'operation_mode parameter' do
      before do
        set_crm_contacts_service = instance_double(::Issues::SetCrmContactsService, execute: nil)
        allow(::Issues::SetCrmContactsService).to receive(:new).and_return(set_crm_contacts_service)
      end

      context 'when omitted' do
        it 'calls SetCrmContactsService with replace_ids param' do
          before_update_in_transaction

          expect_service_called(:replace_ids)
        end
      end

      context 'when APPEND' do
        let(:params) { default_params.merge(operation_mode: 'APPEND') }

        it 'calls SetCrmContactsService with add_ids param' do
          before_update_in_transaction

          expect_service_called(:add_ids)
        end
      end

      context 'when REMOVE' do
        let(:params) { default_params.merge(operation_mode: 'REMOVE') }

        it 'calls SetCrmContactsService with remove_ids param' do
          before_update_in_transaction

          expect_service_called(:remove_ids)
        end
      end
    end

    def expect_service_called(operation_mode)
      expect(::Issues::SetCrmContactsService).to have_received(:new).with(
        project: project,
        current_user: user,
        params: { operation_mode => [contact.id] }
      )
    end
  end
end
