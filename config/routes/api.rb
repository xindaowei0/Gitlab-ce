# frozen_string_literal: true

match '/api/graphql', via: [:get, :post], to: 'graphql#execute'
get '/-/graphql-explorer', to: 'graphql_explorer#show'

::API::API.logger Rails.logger # rubocop:disable Gitlab/RailsLogger
mount ::API::API => '/'
