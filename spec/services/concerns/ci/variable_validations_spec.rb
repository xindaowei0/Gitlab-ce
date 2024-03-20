# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::VariableValidations, feature_category: :secrets_management do
  using RSpec::Parameterized::TableSyntax

  let(:test_class) do
    Class.new(::BaseContainerService) do
      include Ci::VariableValidations
    end
  end

  let_it_be(:project) { create(:project) }

  subject(:test_instance) { test_class.new(container: project) }

  describe '#validate_masked_and_hidden_create!' do
    subject(:validate_create_execution) do
      test_instance.validate_masked_and_hidden_create!(requested_masked_attribute, requested_hidden_attribute)
    end

    context 'when masked and hidden attribute are allowed' do
      where(:requested_masked_attribute, :requested_hidden_attribute) do
        true | true
        false | false
        true | false
      end

      with_them do
        it 'passes the validation' do
          expect do
            validate_create_execution
          end.not_to raise_error
        end
      end
    end

    context 'when masked and hidden attribute are not allowed' do
      where(:requested_masked_attribute, :requested_hidden_attribute) do
        false | true
      end

      with_them do
        it 'raises an error' do
          expect do
            validate_create_execution
          end.to raise_error(Ci::VariableValidations::ValidationError,
            'Masked attribute should be true when variable is hidden')
        end
      end
    end
  end

  describe '#validate_masked_and_hidden_update!' do
    subject(:validate_update_execution) do
      test_instance.validate_masked_and_hidden_update!(variable, requested_masked_attribute, requested_hidden_attribute)
    end

    context 'when update is allowed' do
      where(:stored_masked_attribute, :stored_hidden_attribute, :requested_masked_attribute,
        :requested_hidden_attribute) do
        true | false | true | false
        true | false | false | false
        true | true | true | true
        false | false | true | false
      end

      with_them do
        let(:variable) { build(:ci_variable, masked: stored_masked_attribute, hidden: stored_hidden_attribute) }

        it 'passed the validation' do
          expect do
            validate_update_execution
          end.not_to raise_error
        end
      end
    end

    context 'when update is not allowed' do
      where(:stored_masked_attribute, :stored_hidden_attribute, :requested_masked_attribute,
        :requested_hidden_attribute) do
        true | true | true | false
        true | true | false | false
        false | false | true | true
      end

      with_them do
        let(:variable) { build(:ci_variable, masked: stored_masked_attribute, hidden: stored_hidden_attribute) }

        it 'does not pass the validation' do
          expect do
            validate_update_execution
          end.to raise_error(Ci::VariableValidations::ValidationError,
            'It is not possible to update the hidden variable or change any other variable attributes ' \
            'while the hidden attribute is enabled.')
        end
      end
    end
  end
end
