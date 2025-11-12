# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Npm::ExtractPackageFileWorker, feature_category: :package_registry do
  let_it_be(:package_file) { create(:package_file, :npm) }
  let_it_be(:project) { package_file.project }
  let_it_be(:user) { project.owner }

  let(:deprecate) { true }
  let(:params) { { deprecate: } }

  describe '#peform' do
    subject(:worker) { described_class.new }

    it_behaves_like 'an idempotent worker' do
      let(:job_args) { [user.id, package_file.id, deprecate] }
    end

    context 'with existing package file' do
      it 'calls the extract package file service' do
        expect_next_instance_of(
          ::Packages::Npm::ExtractPackageFileService, package_file:, user:, params:
        ) do |service|
          expect(service).to receive(:execute)
        end

        worker.perform(user.id, package_file.id, deprecate)
      end
    end

    context 'with a non-existing package file' do
      it 'does not call the service' do
        expect(::Packages::Npm::ExtractPackageFileService).not_to receive(:new)

        worker.perform(user.id, non_existing_record_id, deprecate)
      end
    end

    context 'with an exception' do
      let(:exception) { StandardError.new('error') }

      before do
        allow_next_instance_of(
          ::Packages::Npm::ExtractPackageFileService, package_file:, user:, params:
        ) do |service|
          allow(service).to receive(:execute).and_raise(exception)
        end
      end

      it 'calls the error handling service' do
        expect(worker).to receive(:process_package_file_error).with(
          package_file: package_file,
          exception: exception
        )

        worker.perform(user.id, package_file.id, deprecate)
      end
    end
  end
end
