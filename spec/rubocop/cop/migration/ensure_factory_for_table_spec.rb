# frozen_string_literal: true

require 'rubocop_spec_helper'
require_relative '../../../../rubocop/cop/migration/ensure_factory_for_table'

RSpec.describe RuboCop::Cop::Migration::EnsureFactoryForTable, feature_category: :database do
  context 'with faked factories' do
    let(:ee) { true }
    let(:factories) { [] }
    let(:normalized_namespaced_factories) { [] }

    before do
      allow(described_class).to receive_messages(
        factories: factories, normalized_namespaced_factories: normalized_namespaced_factories
      )
      allow(cop).to receive(:ee?).and_return(ee)
    end

    context 'without matching factories' do
      it 'registers an offense when a table does not have a corresponding factory' do
        expect_offense(<<~RUBY)
        create_table :users do |t|
                     ^^^^^^ No factory found for the table `users`.
          t.string :name
          t.timestamps
        end

        create_table "users" do |t|
                     ^^^^^^^ No factory found for the table `users`.
          t.string :name
          t.timestamps
        end
        RUBY
      end

      it 'does not register an offense for non-string and non-symbol table name' do
        expect_no_offenses(<<~RUBY)
        TABLE = :users

        create_table TABLE do |t|
          t.string :name
          t.timestamps
        end
        RUBY
      end

      context 'when non-EE' do
        let(:ee) { false }

        it 'does not register an offense' do
          expect_no_offenses(<<~RUBY)
          create_table :users do |t|
            t.string :name
            t.timestamps
          end
          RUBY
        end
      end
    end

    context 'with matching factories' do
      let(:factories) { ['spec/factories/users.rb'] }

      it 'does not register an offense when a table has a corresponding factory' do
        expect_no_offenses(<<~RUBY)
        create_table :users do |t|
          t.string :name
          t.timestamps
        end
        RUBY
      end

      context 'with namespaced factories' do
        let(:table_name) { 'projects_branch_rules_squash_options' }
        let(:normalized_namespaced_factories) { [table_name] }

        it 'does not register an offense when a table has a corresponding factory' do
          expect_no_offenses(<<~RUBY)
          create_table :#{table_name} do |t|
            t.string :name
            t.timestamps
          end
          RUBY
        end
      end
    end
  end

  describe '.factories' do
    subject { described_class.factories }

    it { is_expected.not_to be_empty }
  end

  describe '.normalized_namespaced_factories' do
    let(:factories) { ['spec/factories/projects/branch_rules/squash_options.rb'] }
    let(:table_name) { 'projects_branch_rules_squash_options' }

    before do
      allow(described_class).to receive(:factories).and_return(factories)
    end

    subject { described_class.normalized_namespaced_factories.first }

    it { is_expected.to eq(table_name) }
  end
end
