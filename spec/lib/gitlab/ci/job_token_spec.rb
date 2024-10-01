# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::JobToken, feature_category: :continuous_integration do
  let_it_be(:user, reload: true) { create(:user) }
  let_it_be(:project, reload: true) { create(:project) }
  let_it_be(:pipeline, reload: true) { create(:ci_pipeline, project: project) }
  let_it_be(:build, reload: true) { create(:ci_build, project: project, pipeline: pipeline, user: user) }

  describe '#allowed_permissions' do
    using RSpec::Parameterized::TableSyntax

    subject(:allowed_permissions) { described_class.new(build).allowed_permissions }

    let(:guest_permissions) do
      [
        :read_build,
        :read_project,
        :read_release
      ]
    end

    let(:developer_permissions) do
      guest_permissions + [
        :build_download_code,
        :build_read_container_image,
        :create_deployment,
        :create_environment,
        :create_package,
        :create_release,
        :destroy_container_image,
        :destroy_environment,
        :destroy_release,
        :read_container_image,
        :read_deployment,
        :read_environment,
        :read_package,
        :read_secure_files,
        :read_terraform_state,
        :update_deployment,
        :update_environment,
        :update_pipeline,
        :update_release
      ]
    end

    let(:maintainer_permissions) do
      developer_permissions + [
        :admin_container_image,
        :admin_secure_files,
        :admin_terraform_state,
        :destroy_deployment,
        :destroy_package,
        :stop_environment
      ]
    end

    let(:owner_permissions) do
      maintainer_permissions + []
    end

    where(:role, :expected_permissions) do
      :guest      | ref(:guest_permissions)
      :developer  | ref(:developer_permissions)
      :maintainer | ref(:maintainer_permissions)
      :owner      | ref(:owner_permissions)
    end

    with_them do
      context "when the user is a #{params[:role]} on the project" do
        before do
          project.add_member(user, role)
        end

        it { expect(allowed_permissions.keys).to match_array(expected_permissions + [:read_job_artifacts]) }

        it 'enables permissions for the source project', :aggregate_failures do
          expected_permissions.each do |permission|
            is_expected.to match(a_hash_including(permission => include(project)))
          end
        end

        it 'enables permissions for the build' do
          is_expected.to match(a_hash_including(read_job_artifacts: match_array([build])))
        end

        context "when the user is also a #{params[:role]} on an allow listed project" do
          let_it_be(:target_project) { create(:project) }
          let_it_be(:project_link) do
            create(
              :ci_job_token_project_scope_link,
              source_project: project,
              target_project: target_project,
              direction: :inbound
            )
          end

          before do
            target_project.add_member(user, role)
          end

          it 'enables permissions for the target project', :aggregate_failures do
            expected_permissions.each do |permission|
              expect(allowed_permissions).to match(a_hash_including(
                permission => include(target_project)
              ))
            end
          end
        end
      end
    end

    context 'when a desired set of permissions are provided' do
      subject(:allowed_permissions) { described_class.new(build, desired_permissions).allowed_permissions }

      let(:desired_permissions) { [] }

      context 'for a developer' do
        let(:desired_permissions) { [:update_pipeline, :destroy_package] }

        before do
          project.add_member(user, :developer)
        end

        it 'includes each desired permission that is allowed' do
          expect(allowed_permissions).to match(
            a_hash_including(update_pipeline: match_array([
              project,
              build
            ]))
          )
        end
      end
    end
  end

  describe '.find' do
    subject(:result) { described_class.find(token) }

    let(:token) { nil }

    context 'when the token is empty' do
      let(:token) { '' }

      it { is_expected.to be_nil }
    end

    context 'when the token is not a JWT' do
      let(:token) { SecureRandom.uuid }

      it { is_expected.to be_nil }
    end

    context 'when the token is a JWT' do
      let(:token) { described_class.new(build).to_jwt }
      let_it_be(:key) { OpenSSL::PKey::RSA.generate(3072) }

      before do
        stub_application_setting(ci_jwt_signing_key: key.to_s)
      end

      it { is_expected.to have_attributes(subject: build) }

      context 'when the token subject is not a Ci::Build' do
        let(:token) { ::Authz::Token.jwt(subject: user, key: key) }

        it { is_expected.to be_nil }
      end

      context 'when the token signature is invalid' do
        let(:token) do
          jwt = described_class.new(build).to_jwt
          header, encoded_body, signature = jwt.split('.', 3)
          body = Gitlab::Json.parse(Base64.decode64(encoded_body))
          body["sub"] = user.to_global_id.to_s
          [header, Base64.encode64(Gitlab::Json.generate(body)), signature].join('.')
        end

        it { is_expected.to be_nil }
      end

      context 'when the token does not have a signature' do
        let(:token) do
          jwt = described_class.new(build).to_jwt
          _header, encoded_body, _signature = jwt.split('.', 3)
          body = Gitlab::Json.parse(Base64.decode64(encoded_body))

          JWT.encode(body, nil, 'none')
        end

        it { is_expected.to be_nil }
      end
    end
  end
end
