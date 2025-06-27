# frozen_string_literal: true

require 'spec_helper'
require 'digest'

SLSA_PROVENANCE_V1_SCHEMA = 'app/validators/json_schemas/slsa/in_toto_v1/provenance_v1.json'

RSpec.describe Ci::Slsa::UploadStatementService, feature_category: :continuous_integration do
  let(:service) { described_class.new(build) }

  describe '#execute' do
    subject(:execute) { service.execute }

    let_it_be(:build) { create(:ci_build, :artifacts, :finished) }
    let_it_be(:provenance_statement) { create(:provenance_statement) }
    let(:statement_artifacts) do
      build.job_artifacts.filter do |artifact|
        artifact.file_type == "slsa_provenance_statement"
      end
    end

    let(:file_contents) { statement_artifact.file.file.read }
    let(:statement_artifact) { statement_artifacts.first }

    before do
      allow(Ci::Slsa::ProvenanceStatement).to receive(:from_build).with(build).and_return(provenance_statement)
    end

    it 'creates exactly one provenance statement' do
      expect(execute[:status]).to eq(:success)
      expect(statement_artifacts.length).to eq(1)
    end

    it 'has an associated file with the correct content' do
      parsed = Gitlab::Json.parse(file_contents)

      schema = JSONSchemer.schema(Pathname.new(SLSA_PROVENANCE_V1_SCHEMA))
      errors = schema.validate(parsed).map { |e| JSONSchemer::Errors.pretty(e) }

      expect(errors).to eq([])
    end

    it 'has the correct checksum' do
      expect(statement_artifact.file_sha256).to eq(Digest::SHA256.hexdigest(file_contents))
    end

    it 'has the correct file_attributes' do
      expect(statement_artifact.filename).to eq("slsa_provenance_statement.json")
      expect(statement_artifact.file_type).to eq("slsa_provenance_statement")
      expect(statement_artifact.file_format).to eq("raw")
      expect(statement_artifact.size).to eq(provenance_statement.to_json.length)
    end

    it 'has the correct accessibility' do
      expect(statement_artifact.accessibility).to eq("private")
    end

    it 'has the correct IDs' do
      expect(statement_artifact.project_id).to eq(build.project.id)
      expect(statement_artifact.job_id).to eq(build.id)
    end

    context "when build is nil" do
      let(:service) { described_class.new(nil) }

      it 'returns an error result' do
        expect(execute[:status]).to eq(:error)
        expect(execute[:message]).to eq("build not provided")
      end
    end

    context "when get_uploaded_file returns nil" do
      it "raises an error" do
        expect(service).to receive(:get_uploaded_file).and_return(nil)

        expect(execute[:status]).to eq(:error)
        expect(execute[:message]).to eq("unable to upload file")
      end
    end

    context "when build already has a slsa_provenance_statement" do
      let_it_be(:build) { create(:ci_build, :artifacts, :finished, :slsa_provenance_statement_report) }

      it 'returns an error result' do
        expect(execute[:status]).to eq(:error)
        expect(execute[:message]).to eq("another artifact of the same type already exists")
      end
    end
  end
end
