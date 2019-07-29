# frozen_string_literal: true

require 'spec_helper'
require Rails.root.join('config', 'initializers', 'protected_paths_parser.rb')

describe ProtectedPathsParser do
  describe '#execute' do
    subject(:parser) { described_class.new(protected_paths) }

    context 'with no protected paths' do
      let(:protected_paths) { [] }

      let(:default_protected_paths) do
        [
          '/users/password',
          '/users/sign_in',
          '/api/v3/session.json',
          '/api/v3/session',
          '/api/v4/session.json',
          '/api/v4/session',
          '/users',
          '/users/confirmation',
          '/unsubscribes/',
          '/import/github/personal_access_token'
        ]
      end

      it 'returns default paths' do
        expect(parser.execute)
          .to match_array(default_protected_paths)
      end
    end

    context 'with protected paths' do
      let(:protected_paths) do
        %w(
          foo
          bar
          baz
        )
      end

      it 'appends a leading slash' do
        expect(parser.execute)
          .to match_array(['/foo', '/bar', '/baz'])
      end
    end
  end
end
