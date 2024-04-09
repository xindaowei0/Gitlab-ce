# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::TerraformModule::Metadata::ExtractFilesService, feature_category: :package_registry do
  subject(:service) { described_class.new(archive_file) }

  describe '#execute' do
    let(:metadata) do
      {
        root: {
          inputs: [
            {
              'name' => 'filename',
              'type' => 'string',
              'default' => 'null',
              'description' => 'The filename of the file to be created.'
            },
            {
              'name' => 'text',
              'type' => 'string',
              'default' => 'null',
              'description' => 'The text contents of the file to be created.'
            }
          ],
          readme: "# Gitlab Local File\n\nThis repository contains a [Terraform](https://www.terraform.io/) " \
                  "module to create a local file.\n\n## How do you use this module?\n\nThis folder defines " \
                  "a [Terraform module](https://www.terraform.io/docs/modules/usage.html), which you can use in " \
                  "your\ncode by adding a `module` configuration and setting its `source` parameter to the URL of " \
                  "this folder:\n\n```hcl\nmodule \"gitlab_local_file\" {\n  source = " \
                  "\"gitlab.com/mattkasa/terraform-modules/gitlab-local-file?ref=master\"\n\n  " \
                  "text = \"Hello World\"\n  filename = \"hello\"\n}\n```\n",
          outputs: [{ 'name' => 'bytes' }],
          resources: ['local_file.file'],
          dependencies: { modules: [], providers: [] }
        }
      }
    end

    shared_examples 'extracting metadata' do
      it 'successfully extracts metadata from archive' do
        result = service.execute

        expect(result).to be_success
        expect(result.payload).to eq(metadata)
      end
    end

    context 'when processing a tar archive' do
      let_it_be(:package_file) { create(:package_file, :terraform_module) }
      let(:archive_file) { Gem::Package::TarReader.new(Zlib::GzipReader.open(package_file.file.path)) }

      it_behaves_like 'extracting metadata'

      context 'with a wrong entry size' do
        before do
          allow(File).to receive(:size).and_return(described_class::MAX_FILE_SIZE + 1)
        end

        it 'raises an ExtractionError' do
          expect do
            service.execute
          end.to raise_error(described_class::ExtractionError, /metadata file has the wrong entry size/)
        end
      end
    end

    context 'when processing a zip archive' do
      let_it_be(:package_file) { create(:package_file, :terraform_module, zip: true) }
      let(:archive_file) { Zip::File.open(package_file.file.path) }

      it_behaves_like 'extracting metadata'

      context 'with a wrong entry size' do
        before do
          allow_next_instance_of(Zip::Entry) do |instance|
            allow(instance).to receive(:extract).and_raise(Zip::EntrySizeError)
          end
        end

        it 'raises an ExtractionError' do
          expect do
            service.execute
          end.to raise_error(described_class::ExtractionError, /metadata file has the wrong entry size/)
        end
      end
    end
  end
end
