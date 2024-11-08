# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::SidekiqMiddleware::DuplicateJobs::CookieValidator, feature_category: :scalability do
  describe '#validate!' do
    subject(:validate) { described_class.new(cookie).validate! }

    context 'with current schema and converter' do
      using RSpec::Parameterized::TableSyntax

      where(:cookie, :want) do
        [
          [
            { 'jid' => '123', 'offsets' => {}, 'wal_locations' => {}, 'existing_wal_locations' => {} },
            { 'jid' => '123', 'offsets' => {}, 'wal_locations' => {}, 'existing_wal_locations' => {} }
          ],
          [
            # empty array is converted to hash
            { 'jid' => '123', 'offsets' => [], 'wal_locations' => [], 'existing_wal_locations' => [] },
            { 'jid' => '123', 'offsets' => {}, 'wal_locations' => {}, 'existing_wal_locations' => {} }
          ],
          [
            # non-empty arrays are kept
            { 'jid' => '123', 'offsets' => ['a'], 'wal_locations' => { 'a' => 1 }, 'existing_wal_locations' => {} },
            { 'jid' => '123', 'offsets' => ['a'], 'wal_locations' => { 'a' => 1 }, 'existing_wal_locations' => {} }
          ],
          [
            # types outside converter is untouched
            { 'jid' => 123, 'offsets' => {}, 'wal_locations' => {}, 'existing_wal_locations' => {} },
            { 'jid' => 123, 'offsets' => {}, 'wal_locations' => {}, 'existing_wal_locations' => {} }
          ],
          [
            # keys outside schema are untouched
            { 'foo' => 1 },
            { 'foo' => 1 }
          ]
        ]
      end

      with_them do
        it 'validates and converts when needed' do
          expect(validate).to eq(want)
        end
      end
    end

    context 'with custom schema and converter' do
      let(:schema) do
        {
          'foo' => String,
          'bar' => Hash,
          'baz' => Array
        }
      end

      using RSpec::Parameterized::TableSyntax

      where(:cookie, :converter, :want) do
        { 'foo' => '123' } | {}                                             | { 'foo' => '123' }
        { 'foo' => 123 }   | { Integer => ->(v) { String(v) } }             | { 'foo' => '123' }
        { 'bar' => [] }    | { Array => ->(val) { val.empty? ? {} : val } } | { 'bar' => {} }
        { 'baz' => {} }    | { Hash => ->(val) { val.empty? ? [] : val } }  | { 'baz' => [] }
      end

      with_them do
        before do
          stub_const("#{described_class}::SCHEMA", schema)
          stub_const("#{described_class}::CONVERTER", converter)
        end

        it 'validates and converts when needed' do
          expect(validate).to eq(want)
        end
      end
    end
  end
end
