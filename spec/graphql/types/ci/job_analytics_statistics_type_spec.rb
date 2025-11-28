# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::Ci::JobAnalyticsStatisticsType, feature_category: :fleet_visibility do
  include GraphqlHelpers

  it 'exposes the expected fields' do
    expected_fields = %i[count rate duration_statistics]

    expect(described_class).to have_graphql_fields(*expected_fields)
  end

  describe 'field resolvers' do
    subject(:resolved_field) do
      resolve_field(field_name, object, args: args, current_user: current_user, object_type: described_class)
    end

    let(:args) { {} }

    let_it_be(:current_user) { create(:user) }

    let(:object) do
      {
        'rate_of_success' => 75.0,
        'rate_of_failed' => 20.0,
        'rate_of_canceled' => 5.0,
        'count_success' => 15,
        'count_failed' => 4,
        'count_canceled' => 1,
        'total_count' => 20,
        'mean' => 10.5,
        'p50' => 8.0,
        'p95' => 15.0
      }
    end

    describe '#count' do
      let(:field_name) { :count }

      context 'with status: SUCCESS' do
        let(:args) { { status: :SUCCESS } }

        it 'returns the count_success value' do
          is_expected.to eq(15)
        end
      end

      context 'with status: FAILED' do
        let(:args) { { status: :FAILED } }

        it 'returns the count_failed value' do
          is_expected.to eq(4)
        end
      end

      context 'without status argument (nil)' do
        let(:args) { { status: nil } }

        it 'returns the total_count value' do
          is_expected.to eq(20)
        end
      end

      context 'when status data is missing' do
        let(:object) { {} }
        let(:args) { { status: :SUCCESS } }

        it 'returns nil' do
          is_expected.to be_nil
        end
      end
    end

    describe '#rate' do
      let(:field_name) { :rate }

      context 'with status: SUCCESS' do
        let(:args) { { status: :SUCCESS } }

        it 'returns the rate_of_success value' do
          is_expected.to eq(75.0)
        end
      end

      context 'with status: FAILED' do
        let(:args) { { status: :FAILED } }

        it 'returns the rate_of_failed value' do
          is_expected.to eq(20.0)
        end
      end

      context 'without status argument (nil)' do
        let(:args) { { status: nil } }

        it 'returns 100.0 (representing all jobs)' do
          is_expected.to eq(100.0)
        end
      end

      context 'when status data is missing' do
        let(:object) { {} }

        let(:args) { { status: :SUCCESS } }

        it 'returns nil' do
          is_expected.to be_nil
        end
      end
    end

    describe '#duration_statistics' do
      it 'exposes duration_statistics field' do
        expect(described_class).to have_graphql_field(:duration_statistics)
      end
    end
  end
end
