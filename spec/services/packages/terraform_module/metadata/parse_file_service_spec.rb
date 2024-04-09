# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::TerraformModule::Metadata::ParseFileService, feature_category: :package_registry do
  subject(:service) { described_class.new(file, path) }

  let(:file) { 'file' }
  let(:path) { 'path' }

  describe '#execute' do
    subject(:execute) { service.execute }

    context 'when the path is invalid' do
      let(:path) { 'invalid/path/file.tf' }

      it 'returns a success response with an empty payload' do
        is_expected.to be_success
        expect(execute.payload).to eq({})
      end
    end

    context 'when the path is valid' do
      context 'when the file name includes README' do
        let(:path) { 'README' }

        it 'parses the README file' do
          expect(service).to receive(:parse_readme)

          execute
        end
      end

      context 'when the file name does not include README' do
        it 'parses the Terraform file' do
          expect(service).to receive(:parse_tf_file)

          execute
        end
      end

      context 'when the file is a README' do
        let(:path) { 'README' }
        let(:file) { StringIO.new('README file') }

        it 'returns a success response with the parsed README' do
          is_expected.to be_success
          expect(execute.payload).to eq({ root: { readme: 'README file' } })
        end
      end

      context 'when the file is a Terraform file' do
        %w[root submodules examples].each do |section|
          context "when the file is a Terraform #{section} file" do
            let(:path) { section == 'root' ? './main.tf' : "./#{section}/module_name/main.tf" }

            context 'for variables' do
              let(:file) do
                StringIO.new(
                  <<~HCL
                    variable "bucket_name" {
                      description = <<EOD
                        A unique bucket name to store files.
                        Must be unique across all of AWS.
                      EOD
                      type = string
                    }

                    variable "region" {
                      type = object({
                        name = string
                        id = number
                      })
                      description = "The AWS region to deploy to."
                      default = "us-west-2"
                      validation {
                        condition = var.region.name != ""
                        error_message = "The region name cannot be empty."
                      }
                      nullable = false
                      sensitive = false
                    }
                  HCL
                )
              end

              it 'returns a success response with the parsed variables' do
                is_expected.to be_success
                expect(execute.payload).to eq(build_module_type_hash(section, {
                  dependencies: { modules: [], providers: [] },
                  inputs: [
                    { 'description' => ' A unique bucket name to store files. Must be unique across all of AWS.',
                      'name' => 'bucket_name',
                      'type' => 'string' },
                    { 'default' => 'us-west-2',
                      'description' => 'The AWS region to deploy to.',
                      'name' => 'region',
                      'type' => 'object({ name = string id = number })' }
                  ],
                  outputs: [], resources: []
                }))
              end
            end

            context 'for outputs' do
              let(:file) do
                StringIO.new(
                  <<~HCL
                    output "bucket_name" {
                      description = "The name of the bucket."
                      value = aws_s3_bucket.bucket_name
                    }

                    output "region" {
                      value = var.region
                      description = "The AWS region to deploy to."
                    }
                  HCL
                )
              end

              it 'returns a success response with the parsed outputs' do
                is_expected.to be_success
                expect(execute.payload).to eq(build_module_type_hash(section, {
                  dependencies: { modules: [], providers: [] },
                  inputs: [],
                  outputs: [
                    { 'description' => 'The name of the bucket.',
                      'name' => 'bucket_name' },
                    { 'description' => 'The AWS region to deploy to.',
                      'name' => 'region' }
                  ],
                  resources: []
                }))
              end
            end

            context 'for resources' do
              let(:file) do
                StringIO.new(
                  <<~HCL
                    resource "aws_s3_bucket" "bucket" {
                      bucket = var.bucket_name
                      acl = "private"
                    }

                    resource "aws_instance" "web" {
                      ami = "ami-0c55b159cbfafe1f0"
                      instance_type = "t2.micro"
                    }
                  HCL
                )
              end

              it 'returns a success response with the parsed resources' do
                is_expected.to be_success
                expect(execute.payload).to eq(build_module_type_hash(section, {
                  dependencies: { modules: [], providers: [] },
                  inputs: [],
                  outputs: [],
                  resources: ['aws_s3_bucket.bucket', 'aws_instance.web']
                }))
              end
            end

            context 'for dependencies' do
              let(:file) do
                StringIO.new(
                  <<~HCL
                    module "vpc" {
                      source = "terraform-aws-modules/vpc/aws",
                      version = "2.0.0"
                      region = var.region
                    }

                    module "ec2" {
                      source = "./modules/ec2",
                      version = "2.0.0"
                    }

                    provider "aws" {
                      region = var.region
                      version = "3.0.0"
                    }

                    terraform {
                      required_version = ">= 0.12"
                      required_providers {
                        aws = {
                          source = "hashicorp/aws"
                          version = "> 3.0.0"
                        }

                        google = {
                          version = ">= 4.28, < 6"
                          source = "hashicorp/google"
                        }
                      }
                      provider_meta "aws" {
                        build_tags = ["aws"]
                      }
                    }
                  HCL
                )
              end

              it 'returns a success response with the parsed dependencies' do
                is_expected.to be_success
                expect(execute.payload).to eq(build_module_type_hash(section, {
                  dependencies: {
                    modules: [{ 'name' => 'vpc', 'source' => 'terraform-aws-modules/vpc/aws', 'version' => '2.0.0' }],
                    providers: [
                      { 'name' => 'aws' },
                      { 'name' => 'aws', 'source' => 'hashicorp/aws', 'version' => '> 3.0.0' },
                      { 'name' => 'google', 'source' => 'hashicorp/google', 'version' => '>= 4.28, < 6' }
                    ]
                  },
                  inputs: [],
                  outputs: [],
                  resources: []
                }))
              end
            end
          end
        end
      end

      def build_module_type_hash(key, content)
        if key == 'root'
          { root: content }
        else
          { key.to_sym => { 'module_name' => content } }
        end
      end
    end

    context 'when an error occurs' do
      it 'tracks the exception' do
        allow(service).to receive(:valid_path?).and_raise(StandardError)

        expect(Gitlab::ErrorTracking).to receive(:track_exception).with(
          an_instance_of(StandardError),
          class: described_class.name
        )

        execute
      end
    end
  end
end
