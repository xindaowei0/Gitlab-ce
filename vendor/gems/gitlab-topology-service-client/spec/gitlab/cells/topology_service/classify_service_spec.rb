# frozen_string_literal: true

require "spec_helper"
require "json"

require_relative "../../../shared_examples/common_service"

RSpec.describe Gitlab::Cells::TopologyService::ClassifyService do
  include_examples "a common service"

  describe "GET /v1/cells" do
    it "#get_cells" do
      res = SetupServer.http_client.get("/v1/cells")
      expect(res).to be_instance_of(Net::HTTPOK)
    end
  end

  describe "POST /v1/classify" do
    context "when no type is passed" do
      it "returns error" do
        res = SetupServer.http_client.post("/v1/classify", "")
        expect(res).to be_instance_of(Net::HTTPBadRequest)
        expect(res.body).to match(/UnknownType/)
      end
    end

    context "when type is `FirstCell`" do
      it "returns 200 OK" do
        res = SetupServer.http_client.post("/v1/classify", { type: "FirstCell" }.to_json)
        expect(res).to be_instance_of(Net::HTTPOK)
      end
    end

    context "when type is `SessionPrefix`" do
      context "when the value matches a cell" do
        it "returns 200 OK" do
          res = SetupServer.http_client.post("/v1/classify", { type: "SessionPrefix", value: "cell-1" }.to_json)
          expect(res).to be_instance_of(Net::HTTPOK)
          expect(JSON.parse(res.body)).to eq(
            { "action" => "Proxy", "proxy" => { "address" => "my.cell-1.example.com" } }
          )
        end
      end

      context "when the value does not match any cell" do
        it "returns 404 Not Found" do
          res = SetupServer.http_client.post("/v1/classify", { type: "SessionPrefix", value: "wrong_value" }.to_json)
          expect(res).to be_instance_of(Net::HTTPNotFound)
        end
      end
    end
  end

  describe "#classify" do
    let(:service) { SetupServer.service_client(described_class) }

    context "when type is `FirstCell`" do
      let(:req) { Gitlab::Cells::TopologyService::ClassifyRequest.new(type: "FirstCell") }

      it "returns response" do
        expect(service.classify(req)).not_to be_nil
      end
    end

    context "when type is `SessionPrefix`" do
      let(:req) { Gitlab::Cells::TopologyService::ClassifyRequest.new(type: "SessionPrefix", value: value) }

      context "when the value matches a cell" do
        let(:value) { "cell-1" }

        it "returns response" do
          expect(service.classify(req)).not_to be_nil
        end
      end

      context "when the value does not match any cell" do
        let(:value) { "wrong_value" }

        it "returns error" do
          expect { service.classify(req) }.to raise_error(GRPC::NotFound)
        end
      end
    end
  end
end
