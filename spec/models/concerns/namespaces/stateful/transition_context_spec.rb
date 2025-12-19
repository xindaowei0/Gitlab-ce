# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Namespaces::Stateful::TransitionContext, feature_category: :groups_and_projects do
  let_it_be(:user) { create(:user) }
  let_it_be_with_reload(:namespace) { create(:namespace) }

  describe '#transition_args' do
    it 'extracts args from transition' do
      transition = Struct.new(:args).new([{ current_user: user }])

      result = namespace.send(:transition_args, transition)

      expect(result).to eq({ current_user: user })
    end

    it 'returns empty hash when args is nil' do
      transition = Struct.new(:args).new([nil])

      result = namespace.send(:transition_args, transition)

      expect(result).to eq({})
    end

    it 'returns empty hash when args array is empty' do
      transition = Struct.new(:args).new([])

      result = namespace.send(:transition_args, transition)

      expect(result).to eq({})
    end
  end

  describe '#current_user' do
    it 'extracts current_user from transition args' do
      transition = Struct.new(:args).new([{ current_user: user }])

      result = namespace.send(:current_user, transition)

      expect(result).to eq(user)
    end

    it 'returns nil when current_user is not provided' do
      transition = Struct.new(:args).new([{}])

      result = namespace.send(:current_user, transition)

      expect(result).to be_nil
    end

    it 'returns nil when args is empty' do
      transition = Struct.new(:args).new([])

      result = namespace.send(:current_user, transition)

      expect(result).to be_nil
    end
  end

  describe '#transition_correlation_id' do
    it 'uses provided correlation_id from transition args' do
      custom_correlation_id = 'custom-correlation-id-123'
      transition = Struct.new(:args).new([{ correlation_id: custom_correlation_id }])

      result = namespace.send(:transition_correlation_id, transition)

      expect(result).to eq(custom_correlation_id)
    end

    it 'uses current correlation_id when not provided in args' do
      transition = Struct.new(:args).new([{}])

      allow(Labkit::Correlation::CorrelationId).to receive(:current_id).and_return('auto-correlation-id')

      result = namespace.send(:transition_correlation_id, transition)

      expect(result).to eq('auto-correlation-id')
    end

    it 'uses current correlation_id when args is empty' do
      transition = Struct.new(:args).new([])

      allow(Labkit::Correlation::CorrelationId).to receive(:current_id).and_return('auto-correlation-id')

      result = namespace.send(:transition_correlation_id, transition)

      expect(result).to eq('auto-correlation-id')
    end
  end
end
