# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CloudConnector::DatabaseDataLoader, feature_category: :cloud_connector do
  subject(:data_loader) { described_class.new(Gitlab::CloudConnector::DataModel::UnitPrimitive) }

  describe '.load!' do
    context 'when there is valid data in the database' do
      before do
        allow(data_loader).to receive(:valid?).and_return(true)
      end

      it 'loads the data and returns a Gitlab::CloudConnector::DataModel class' do
        expect(data_loader.load!).to be_an_instance_of(Gitlab::CloudConnector::DataModel::UnitPrimitive)
      end
    end

    context 'when there is no valid data in the database' do
      before do
        allow(data_loader).to receive(:valid?).and_return(false)
      end

      it 'calls the load! method on the default data loader class' do
        expect { data_loader.load! }.to raise_error("Invalid Cloud Connector catalog data in the database")
      end
    end
  end
end
