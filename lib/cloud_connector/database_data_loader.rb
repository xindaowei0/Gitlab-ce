# frozen_string_literal: true

module CloudConnector
  class DatabaseDataLoader < Gitlab::CloudConnector::DataModel::AbstractDataLoader
    def load!
      # set Gitlab::CloudConnector::Configuration.data_loader_class= in the startup
      if valid?
        'valid'
        # load data
      else
        'invalid'
        # fall back to default (yaml)?
      end
    end

    def valid?
      true
    end
  end
end
