# frozen_string_literal: true

require 'spec_helper'

RSpec.describe AccessTokenValidationService, feature_category: :system_access do
  describe ".include_any_scope?" do
    let(:request) { double("request") }

    it "returns true if the required scope is present in the token's scopes" do
      token = double("token", scopes: [:api, :read_user])
      scopes = [:api]

      expect(described_class.new(token, request: request).include_any_scope?(scopes)).to be(true)
    end

    it "returns true if more than one of the required scopes is present in the token's scopes" do
      token = double("token", scopes: [:api, :read_user, :other_scope])
      scopes = [:api, :other_scope]

      expect(described_class.new(token, request: request).include_any_scope?(scopes)).to be(true)
    end

    it "returns true if the list of required scopes is an exact match for the token's scopes" do
      token = double("token", scopes: [:api, :read_user, :other_scope])
      scopes = [:api, :read_user, :other_scope]

      expect(described_class.new(token, request: request).include_any_scope?(scopes)).to be(true)
    end

    it "returns true if the list of required scopes contains all of the token's scopes, in addition to others" do
      token = double("token", scopes: [:api, :read_user])
      scopes = [:api, :read_user, :other_scope]

      expect(described_class.new(token, request: request).include_any_scope?(scopes)).to be(true)
    end

    it 'returns true if the list of required scopes is blank' do
      token = double("token", scopes: [])
      scopes = []

      expect(described_class.new(token, request: request).include_any_scope?(scopes)).to be(true)
    end

    it "returns false if there are no scopes in common between the required scopes and the token scopes" do
      token = double("token", scopes: [:api, :read_user])
      scopes = [:other_scope]

      expect(described_class.new(token, request: request).include_any_scope?(scopes)).to be(false)
    end

    context "conditions" do
      it "ignores any scopes whose `if` condition returns false" do
        token = double("token", scopes: [:api, :read_user])
        scopes = [API::Scope.new(:api, if: ->(_) { false })]

        expect(described_class.new(token, request: request).include_any_scope?(scopes)).to be(false)
      end

      it "does not ignore scopes whose `if` condition is not set" do
        token = double("token", scopes: [:api, :read_user])
        scopes = [API::Scope.new(:api, if: ->(_) { false }), :read_user]

        expect(described_class.new(token, request: request).include_any_scope?(scopes)).to be(true)
      end

      it "does not ignore scopes whose `if` condition returns true" do
        token = double("token", scopes: [:api, :read_user])
        scopes = [API::Scope.new(:api, if: ->(_) { true }), API::Scope.new(:read_user, if: ->(_) { false })]

        expect(described_class.new(token, request: request).include_any_scope?(scopes)).to be(true)
      end
    end
  end

  describe '#validate_advanced_scopes!' do
    let(:request) { double('request') }
    let(:token) { double('token', advanced_scopes: advanced_scopes) }
    let(:service) { described_class.new(token, request: request) }

    subject(:validation_result) { service.validate_advanced_scopes! }

    before do
      allow(Gitlab::UntrustedRegexp).to receive(:new).and_call_original
    end

    shared_examples 'returning the result of validation' do
      before do
        allow(request).to receive(:request_method).and_return(request_method)
        allow(request).to receive(:path).and_return(request_path)
      end

      it "returns the correct validation result" do
        expect(validation_result).to eq(expected_result)
      end
    end

    context 'when there is a matching advanced scope' do
      let(:advanced_scopes) { "GET /some_path" }
      let(:request_method) { 'GET' }
      let(:request_path) { '/some_path' }
      let(:expected_result) { :valid }

      include_examples 'returning the result of validation'
    end

    context 'when there is no matching advanced scope' do
      let(:advanced_scopes) { "POST /some_path\nPUT /another_path" }
      let(:request_method) { 'GET' }
      let(:request_path) { '/some_path' }
      let(:expected_result) { :insufficient_scope }

      include_examples 'returning the result of validation'
    end

    context 'when scopes are empty' do
      let(:advanced_scopes) { '' }
      let(:request_method) { 'GET' }
      let(:request_path) { '/some_path' }
      let(:expected_result) { :insufficient_scope }

      include_examples 'returning the result of validation'
    end

    context 'when request method and path do not match any scope' do
      let(:advanced_scopes) { "POST /some_path\nPUT /another_path" }
      let(:request_method) { 'DELETE' }
      let(:request_path) { '/non_matching_path' }
      let(:expected_result) { :insufficient_scope }

      include_examples 'returning the result of validation'
    end

    context 'when multiple scopes are provided and one matches' do
      let(:advanced_scopes) { "GET /some_path\nPOST /another_path" }
      let(:request_method) { 'POST' }
      let(:request_path) { '/another_path' }
      let(:expected_result) { :valid }

      include_examples 'returning the result of validation'
    end
  end
end
