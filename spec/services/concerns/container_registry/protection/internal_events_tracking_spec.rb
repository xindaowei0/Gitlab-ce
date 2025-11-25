# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ContainerRegistry::Protection::InternalEventsTracking, feature_category: :container_registry do
  let_it_be(:project) { create(:project) }
  let_it_be(:user) { create(:user) }

  let(:service_class) do
    Class.new do
      include ContainerRegistry::Protection::InternalEventsTracking

      attr_reader :current_user

      def initialize(current_user)
        @current_user = current_user
      end
    end
  end

  let(:service) { service_class.new(user) }

  describe '#track_repository_rule_creation' do
    let(:protection_rule) { create(:container_registry_protection_rule, project: project) }

    it 'tracks the repository rule creation event' do
      expect(service).to receive(:track_internal_event).with(
        'create_container_repository_protection_rule',
        project: project,
        namespace: project.namespace,
        user: user
      )

      service.track_repository_rule_creation(protection_rule)
    end
  end

  describe '#track_repository_rule_deletion' do
    let(:protection_rule) { create(:container_registry_protection_rule, project: project) }

    it 'tracks the repository rule deletion event' do
      expect(service).to receive(:track_internal_event).with(
        'delete_container_repository_protection_rule',
        project: project,
        namespace: project.namespace,
        user: user
      )

      service.track_repository_rule_deletion(protection_rule)
    end
  end

  describe '#track_protection_rule_event' do
    let(:protection_rule) { create(:container_registry_protection_rule, project: project) }

    context 'without additional_properties' do
      it 'tracks the event without additional_properties' do
        expect(service).to receive(:track_internal_event).with(
          'test_event',
          project: project,
          namespace: project.namespace,
          user: user
        )

        service.send(:track_protection_rule_event, 'test_event', protection_rule)
      end
    end

    context 'with additional_properties' do
      it 'tracks the event with additional_properties' do
        additional_properties = { key: 'value', another_key: 'another_value' }

        expect(service).to receive(:track_internal_event).with(
          'test_event',
          project: project,
          namespace: project.namespace,
          user: user,
          additional_properties: additional_properties
        )

        service.send(:track_protection_rule_event, 'test_event', protection_rule, additional_properties)
      end
    end

    context 'with empty additional_properties' do
      it 'tracks the event without additional_properties when empty hash is provided' do
        expect(service).to receive(:track_internal_event).with(
          'test_event',
          project: project,
          namespace: project.namespace,
          user: user
        )

        service.send(:track_protection_rule_event, 'test_event', protection_rule, {})
      end
    end
  end
end
