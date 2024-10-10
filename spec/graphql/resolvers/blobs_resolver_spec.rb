# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::BlobsResolver, feature_category: :source_code_management do
  include GraphqlHelpers
  include RepoHelpers
  include FakeBlobHelpers

  describe '.resolver_complexity' do
    it 'adds one per path being resolved' do
      control = described_class.resolver_complexity({}, child_complexity: 1)

      expect(described_class.resolver_complexity({ paths: %w[a b c] }, child_complexity: 1))
        .to eq(control + 3)
    end
  end

  describe '#resolve' do
    let_it_be(:user) { create(:user) }
    let_it_be(:project) { create(:project, :repository) }

    let(:repository) { project.repository }
    let(:args) { { paths: paths, ref: ref } }
    let(:paths) { [] }
    let(:ref) { nil }

    subject(:resolve_blobs) { resolve(described_class, obj: repository, args: args, ctx: { current_user: user }) }

    context 'when unauthorized' do
      it 'generates an error' do
        expect_graphql_error_to_be_created(Gitlab::Graphql::Errors::ResourceNotAvailable) do
          resolve_blobs
        end
      end
    end

    context 'when authorized' do
      before do
        project.add_developer(user)
      end

      context 'using no filter' do
        it 'returns nothing' do
          is_expected.to be_empty
        end
      end

      context 'using paths filter' do
        let(:paths) { ['README.md'] }

        it 'returns the specified blobs for HEAD' do
          is_expected.to contain_exactly(have_attributes(path: 'README.md'))
        end

        context 'with a path to a symlinked file' do
          let(:path) { 'text-to-symlink.txt' }
          let(:paths) { [path] }
          let(:ref) { 'diff-files-text-to-symlink' }
          let(:target_blob) { repository.blob_at(ref, 'README') }

          context 'when the symlink has zero hops' do
            it 'proxies the size, data, and binary values from the target blob' do
              is_expected.to contain_exactly(
                have_attributes(
                  path: path,
                  data: target_blob.data,
                  size: target_blob.size,
                  binary: target_blob.binary?
                )
              )
            end
          end

          context 'when the symlink has 2 hops' do
            let(:path) { 'one' }
            let(:intermidiate_path) { 'two' }
            let(:target_path) { 'three' }
            let(:target_data) { 'target_data' }
            let(:blob) do
              fake_blob(
                path: path,
                data: "./#{intermidiate_path}\n",
                binary: false,
                size: 10,
                mode: Blob::MODE_SYMLINK,
                commit_id: ref
              )
            end

            let(:intermediate_blob) do
              fake_blob(
                path: intermidiate_path,
                data: "./#{target_path}\n",
                binary: false,
                size: 10,
                mode: Blob::MODE_SYMLINK,
                commit_id: ref
              )
            end

            let(:target_blob) do
              fake_blob(
                path: target_path,
                data: target_data,
                binary: false,
                size: 150000,
                commit_id: ref
              )
            end

            before do
              allow(repository).to receive(:blobs_at).with([[ref, path]]).and_return([blob])
              allow(repository).to receive(:blob_at).with(ref, intermidiate_path).and_return(intermediate_blob)
              allow(repository).to receive(:blob_at).with(ref, target_path).and_return(target_blob)
            end

            it 'proxies the size, data, and binary values from the target blob' do
              is_expected.to contain_exactly(
                have_attributes(
                  path: path,
                  data: target_blob.data,
                  size: target_blob.size,
                  binary: target_blob.binary?
                )
              )
            end
          end

          context 'when the symlink has 3 hops' do
            let(:path) { 'one' }
            let(:intermediate_path_1) { 'two' }
            let(:intermidiate_path_2) { 'three' }
            let(:target_path) { 'four' }
            let(:target_data) { 'target_data' }
            let(:blob) do
              fake_blob(
                path: path,
                data: "./#{intermidiate_path_1}\n",
                binary: false,
                size: 10,
                mode: Blob::MODE_SYMLINK,
                commit_id: ref
              )
            end

            let(:intermediate_blob_1) do
              fake_blob(
                path: intermidiate_path_1,
                data: "./#{intermidiate_path_2}\n",
                binary: false,
                size: 10,
                mode: Blob::MODE_SYMLINK,
                commit_id: ref
              )
            end

            let(:intermediate_blob_2) do
              fake_blob(
                path: intermidiate_path_2,
                data: "./#{target_path}\n",
                binary: false,
                size: 10,
                mode: Blob::MODE_SYMLINK,
                commit_id: ref
              )
            end

            let(:target_blob) do
              fake_blob(
                path: target_path,
                data: target_data,
                binary: false,
                size: 150000,
                commit_id: ref
              )
            end

            before do
              allow(repository).to receive(:blobs_at).with([[ref, path]]).and_return([blob])
              allow(repository).to receive(:blob_at).with(ref, intermidiate_path_1).and_return(intermediate_blob_1)
              allow(repository).to receive(:blob_at).with(ref, intermidiate_path_2).and_return(intermediate_blob_2)
              allow(repository).to receive(:blob_at).with(ref, target_path).and_return(target_blob)
            end

            it "returns the original blob's data" do
              is_expected.to contain_exactly(
                have_attributes(
                  path: path,
                  data: blob.data,
                  size: blob.size,
                  binary: blob.binary?
                )
              )
            end
          end

          context 'when the symlink has a circular reference' do
            let(:path) { 'README' }
            let(:target_path) { 'text-to-symlink.txt' }
            let(:blob) do
              fake_blob(
                path: path,
                data: "./#{target_path}\n",
                binary: false,
                size: 10,
                mode: Blob::MODE_SYMLINK,
                commit_id: ref
              )
            end

            before do
              allow(repository).to receive(:blobs_at).with([[ref, path]]).and_return([blob])
            end

            it 'returns the original blob' do
              is_expected.to contain_exactly(
                have_attributes(path: blob.path, data: blob.data, size: blob.size, binary: blob.binary?)
              )
            end
          end

          context 'when the symlink is self-referencing' do
            let(:path) { 'README' }
            let(:target_path) { 'README' }
            let(:blob) do
              fake_blob(
                path: path,
                data: "./#{target_path}\n",
                binary: false,
                size: 10,
                mode: Blob::MODE_SYMLINK,
                commit_id: ref
              )
            end

            before do
              allow(repository).to receive(:blobs_at).with([[ref, path]]).and_return([blob])
              allow(repository).to receive(:blob_at)
            end

            it 'returns the original blob' do
              is_expected.to contain_exactly(
                have_attributes(path: blob.path, data: blob.data, size: blob.size, binary: blob.binary?)
              )
              expect(repository).not_to have_received(:blob_at)
            end
          end
        end

        context 'specifying a non-existent blob' do
          let(:paths) { ['non-existent'] }

          it 'returns nothing' do
            is_expected.to be_empty
          end
        end

        context 'when specifying a branch ref' do
          let(:ref) { 'add-pdf-file' }
          let(:args) { { paths: paths, ref: ref, ref_type: ref_type } }
          let(:paths) { ['files/pdf/test.pdf', 'README.md'] }

          context 'and no ref_type is specified' do
            let(:ref_type) { nil }

            it 'returns the specified blobs for that ref' do
              is_expected.to contain_exactly(
                have_attributes(path: 'files/pdf/test.pdf'),
                have_attributes(path: 'README.md')
              )
            end

            context 'and a tag with the same name exists' do
              let(:ref) { SecureRandom.uuid }

              before do
                project.repository.create_branch(ref)
                create_file_in_repo(project, ref, ref, 'branch_file', 'Test file', commit_message: 'Add new content')
                project.repository.add_tag(project.owner, sample_commit.id, ref)
              end

              it 'returns the specified blobs for the tag' do
                is_expected.to contain_exactly(
                  have_attributes(path: 'README.md')
                )
              end
            end
          end

          context 'and ref_type is for branches' do
            let(:args) { { paths: paths, ref: ref, ref_type: 'heads' } }

            it 'returns nothing' do
              is_expected.to contain_exactly(
                have_attributes(path: 'files/pdf/test.pdf'),
                have_attributes(path: 'README.md')
              )
            end
          end

          context 'and ref_type is for tags' do
            let(:args) { { paths: paths, ref: ref, ref_type: 'tags' } }

            it 'returns nothing' do
              is_expected.to be_empty
            end
          end
        end

        context 'when specifying a tag ref' do
          let(:ref) { 'v1.0.0' }

          let(:args) { { paths: paths, ref: ref, ref_type: ref_type } }

          context 'and no ref_type is specified' do
            let(:ref_type) { nil }

            it 'returns the specified blobs for that ref' do
              is_expected.to contain_exactly(
                have_attributes(path: 'README.md')
              )
            end
          end

          context 'and ref_type is for tags' do
            let(:ref_type) { 'tags' }

            it 'returns the specified blobs for that ref' do
              is_expected.to contain_exactly(
                have_attributes(path: 'README.md')
              )
            end
          end

          context 'and ref_type is for branches' do
            let(:ref_type) { 'heads' }

            it 'returns nothing' do
              is_expected.to be_empty
            end
          end
        end

        context 'when specifying HEAD ref' do
          let(:ref) { 'HEAD' }

          it 'returns the specified blobs for HEAD' do
            is_expected.to contain_exactly(have_attributes(path: 'README.md'))
          end
        end

        context 'when specifying an invalid ref' do
          let(:ref) { 'ma:in' }

          it 'raises an ArgumentError' do
            expect_graphql_error_to_be_created(Gitlab::Graphql::Errors::ArgumentError, 'Ref is not valid') do
              resolve_blobs
            end
          end
        end

        context 'when passing an empty ref' do
          let(:ref) { '' }

          it 'raises an ArgumentError' do
            expect_graphql_error_to_be_created(Gitlab::Graphql::Errors::ArgumentError, 'Ref is not valid') do
              resolve_blobs
            end
          end
        end
      end
    end
  end
end
