# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Import::BulkImports::UpdateSourceUsersService, :clean_gitlab_redis_shared_state,
  feature_category: :importers do
  let_it_be(:portable) { create(:group) }
  let_it_be(:bulk_import) { create(:bulk_import, :with_configuration) }
  let_it_be(:source_hostname) { bulk_import.configuration.source_hostname }

  let_it_be(:import_source_user_1) do
    create(:import_source_user,
      namespace: portable,
      import_type: Import::SOURCE_DIRECT_TRANSFER,
      source_hostname: source_hostname,
      source_username: nil,
      source_name: nil
    )
  end

  let_it_be(:import_source_user_2) do
    create(:import_source_user,
      namespace: portable,
      import_type: Import::SOURCE_DIRECT_TRANSFER,
      source_hostname: source_hostname,
      source_username: nil,
      source_name: nil
    )
  end

  let_it_be(:import_source_user_3) do
    create(:import_source_user,
      namespace: portable,
      import_type: Import::SOURCE_DIRECT_TRANSFER,
      source_hostname: source_hostname,
      source_username: nil,
      source_name: nil
    )
  end

  let_it_be(:import_source_user_4) do
    create(:import_source_user,
      namespace: portable,
      import_type: Import::SOURCE_DIRECT_TRANSFER,
      source_hostname: source_hostname,
      source_username: 'johndoe',
      source_name: 'John Doe'
    )
  end

  let_it_be(:source_user_identifiers) do
    [
      "gid://gitlab/User/#{import_source_user_1.source_user_identifier}",
      "gid://gitlab/User/#{import_source_user_2.source_user_identifier}",
      "gid://gitlab/User/#{import_source_user_3.source_user_identifier}"
    ]
  end

  let_it_be(:node_0) { graphql_response_node(gid: source_user_identifiers[0]) }
  let_it_be(:node_1) { graphql_response_node(gid: source_user_identifiers[1]) }
  let_it_be(:node_2) { graphql_response_node(gid: source_user_identifiers[2]) }

  def graphql_response_node(gid:, name: 'Name', username: 'username')
    {
      'id' => gid,
      'name' => name,
      'username' => username
    }
  end

  def graphql_response(nodes = [], has_next_page = false, next_page = '')
    instance_double(
      GraphQL::Client::Response,
      original_hash: {
        'page_info' => {
          'next_page' => next_page,
          'has_next_page' => has_next_page
        },
        'data' => {
          'users' => {
            'nodes' => nodes
          }
        }
      }
    )
  end

  subject(:service) { described_class.new(bulk_import: bulk_import, namespace: portable, force: true) }

  describe '#execute' do
    it 'updates missing source user details' do
      expect_next_instance_of(BulkImports::Clients::Graphql) do |client|
        expect(client).to receive(:parse).and_return('query')

        expect(client).to receive(:execute)
          .with('query', ids: source_user_identifiers, after: nil)
          .and_return(graphql_response([node_0]))
      end

      service.execute

      expect(import_source_user_1.reload.source_name).to be_present
      expect(import_source_user_1.source_username).to be_present
      expect(import_source_user_1.placeholder_user.reload.name).to be_present
      expect(import_source_user_1.placeholder_user.username).to be_present
      expect(import_source_user_4.reload.source_name).to eq('John Doe')
      expect(import_source_user_4.source_username).to eq('johndoe')
    end
  end
end
