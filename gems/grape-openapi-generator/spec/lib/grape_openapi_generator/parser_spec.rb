require 'spec_helper'
require 'grape'
require 'grape-entity'
require_relative '../../fixtures/endpoints/audit_events'
require_relative '../../fixtures/entities/audit_event'

RSpec.describe GrapeOpenapiGenerator::Parser do
  let(:api_class) { Endpoints::AuditEvents }

  describe '#initialize' do
    it 'initializes with an API class' do
      parser = GrapeOpenapiGenerator::Parser.new(api_class)
      expect(parser.api_class).to eq(api_class)
    end
  end

  describe '#parse' do
    subject { GrapeOpenapiGenerator::Parser.new(api_class).parse }

    context 'when using the AuditEvent API' do
      it 'has the correct number of endpoints' do
        expect(subject.count).to eq(1)
      end

      context 'GET audit_events' do
        it 'has the correct method' do
          expect(subject.first[:method]).to eq('get')
        end

        it 'has the correct path' do
          expect(subject.first[:path]).to eq('/api/v4/audit_events(.json)')
        end

        it 'has the correct description' do
          expect(subject.first[:description]).to include('Get a list of audit events')
        end

        it 'has the correct summary' do
          expect(subject.first[:summary]).to eq('Get a list of audit events')
        end

        it 'has the correct parameters' do
          parameters = subject.first[:parameters]
          expect(parameters).to be_a(Array)
          expect(parameters.map { |i| i[:name] }).to eq(%w[user_id action page per_page])
        end
      end
    end
  end
end
