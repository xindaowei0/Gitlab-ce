# frozen_string_literal: true

module CloudConnector
  class DatabaseDataLoader < Gitlab::CloudConnector::DataModel::AbstractDataLoader
    def load!
      pending
    end

    def valid?
      true
    end
  end
end
