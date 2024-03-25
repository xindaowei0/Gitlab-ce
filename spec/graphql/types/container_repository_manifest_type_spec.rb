# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GitlabSchema.types['ContainerRepositoryManifest'], feature_category: :container_registry do
  fields = %i[payload userPermissions]

  it { expect(described_class.graphql_name).to eq('ContainerRepositoryManifest') }

  it { expect(described_class.description).to eq('A manifest from a container repository') }

  it { expect(described_class).to require_graphql_authorizations(:read_container_image) }

  it { expect(described_class).to have_graphql_fields(fields) }

  it { expect(described_class).to expose_permissions_using(Types::PermissionTypes::ContainerRepository) }
end
