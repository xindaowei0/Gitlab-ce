# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Deprecator, feature_category: :tooling do
  context 'with correct configuration' do
    describe 'deprecating instance method' do
      let(:instance) { Gitlab::Deprecator::Fixtures::TestGitlabDeprecator.new }

      context 'when using a deprecated method without allowance' do
        it 'raises `DeprecatedMethodUseError`' do
          expect { instance.deprecated_instance_method }.to raise_error Gitlab::Deprecator::DeprecatedMethodUseError
        end
      end

      context 'when using the deprecated method with an allowed execution path' do
        it 'does not raise any error' do
          expect { instance.method_calling_deprecated_method }.not_to raise_error
        end
      end
    end

    describe 'deprecating singleton method' do
      context 'when using a deprecated method without allowance' do
        it 'raises `DeprecatedMethodUseError`' do
          expect { Gitlab::Deprecator::Fixtures::TestGitlabDeprecator.deprecated_singleton_method }
            .to raise_error Gitlab::Deprecator::DeprecatedMethodUseError
        end
      end

      context 'when using the deprecated method with an allowed execution path' do
        it 'does not raise any error' do
          expect { Gitlab::Deprecator::Fixtures::TestGitlabDeprecator.method_calling_deprecated_singleton_method }
            .not_to raise_error
        end
      end
    end
  end

  context 'with incorrect configuration' do
    let(:class_with_incorrect_configuration) do
      Class.new do
        extend Gitlab::Deprecator::Dsl

        gl_deprecate :deprecated_method, reference: 'https://gitlabb.com'
      end
    end

    it 'raises `InvalidReferenceError`' do
      expect { class_with_incorrect_configuration }.to raise_error Gitlab::Deprecator::InvalidReferenceError
    end
  end
end
