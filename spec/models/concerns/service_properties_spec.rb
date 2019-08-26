# frozen_string_literal: true

require 'spec_helper'

describe ServiceProperties do
  class BasicService
    include ServiceProperties

    attr_accessor :properties

    def initialize
      self.properties = {}
    end

    def save
      reset_updated_properties
    end
  end

  let(:service_class) { BasicService }
  let(:service) { service_class.new }

  shared_examples 'property' do |getter:, changed:, touched:, previous:|
    it 'accesses via getter' do
      expect(service.key).to eq(getter)
    end

    it 'marks as changed' do
      expect(service.key_changed?).to eq(changed)
    end

    it 'marks as touched' do
      expect(service.key_touched?).to eq(touched)
    end

    it 'returns the previous value' do
      expect(service.key_was).to eq(previous)
    end
  end

  shared_examples 'unset property' do
    it_behaves_like 'property',
      getter: nil, changed: false, touched: false, previous: nil
  end

  shared_examples 'changed property' do |getter:, previous: nil|
    it_behaves_like 'property',
      getter: getter, changed: true, touched: true, previous: previous
  end

  describe '.prop_accessor' do
    let(:service_class) do
      Class.new(BasicService) do
        prop_accessor :key
      end
    end

    context 'when not set' do
      it 'does not populate properties' do
        expect(service.properties).to be_empty
      end

      it_behaves_like 'unset property'
    end

    context 'when set' do
      before do
        service.key = 'value'
      end

      it 'populates properties' do
        expect(service.properties).to eq('key' => 'value')
      end

      it_behaves_like 'changed property', getter: 'value'
    end

    context 'when set again' do
      before do
        service.key = 'old'
        service.save
        service.key = 'new'
      end

      it 'populates properties' do
        expect(service.properties).to eq('key' => 'new')
      end

      it_behaves_like 'changed property', getter: 'new', previous: 'old'
    end

    describe 'with existing getter method' do
      let(:service_class) do
        Class.new(BasicService) do
          prop_accessor :http_method

          def http_method
            :intercepted
          end
        end
      end

      it 'does not overwrite existing getter' do
        expect(service.http_method).to eq(:intercepted)
      end
    end
  end

  describe '.bool_accessor' do
    let(:service_class) do
      Class.new(BasicService) do
        boolean_accessor :key
      end
    end

    context 'when not set' do
      it 'does not populate properties' do
        expect(service.properties).to be_empty
      end

      it 'accessible via query method' do
        expect(service.key?).to eq(false)
      end

      it_behaves_like 'unset property'
    end

    context 'when set' do
      before do
        service.key = true
      end

      it 'populates properties' do
        expect(service.properties).to eq('key' => true)
      end

      it 'accessible via query method' do
        expect(service.key?).to eq(true)
      end

      it_behaves_like 'changed property', getter: true
    end

    context 'when utilizing "false values"' do
      using RSpec::Parameterized::TableSyntax

      where(:value, :query) do
        nil     | false
        ''      | false
        '0'     | false
        'f'     | false
        'F'     | false
        'false' | false
        'FALSE' | false
        'off'   | false
        'OFF'   | false
        'other' | true
      end

      with_them do
        before do
          service.key = value
        end

        it 'converts to boolean' do
          expect(service.key?).to eq(query)
        end
      end
    end
  end
end
