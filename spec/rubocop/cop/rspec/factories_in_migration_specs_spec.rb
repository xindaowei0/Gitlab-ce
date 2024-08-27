# frozen_string_literal: true

require 'rubocop_spec_helper'

require_relative '../../../../rubocop/cop/rspec/factories_in_migration_specs'

RSpec.describe RuboCop::Cop::RSpec::FactoriesInMigrationSpecs do
  shared_examples 'an offensive factory call' do |namespace|
    %i[build build_list create create_list attributes_for].each do |forbidden_method|
      namespaced_forbidden_method = "#{namespace}#{forbidden_method}"

      it "registers an offense for #{namespaced_forbidden_method} with one arg" do
        expect_offense(<<-RUBY)
        describe 'foo' do
          let(:user) { #{namespaced_forbidden_method}(:user) }
                       #{'^' * (namespaced_forbidden_method.size + 7)} Don't use FactoryBot.#{forbidden_method} in migration specs, use `table` instead.
        end
        RUBY
      end

      it "registers an offense for #{namespaced_forbidden_method} with multiple args" do
        expect_offense(<<-RUBY)
        describe 'foo' do
          let(:user) { #{namespaced_forbidden_method}(:user, project: project) }
                       #{'^' * (namespaced_forbidden_method.size + 25)} Don't use FactoryBot.#{forbidden_method} in migration specs, use `table` instead.
        end
        RUBY
      end
    end
  end

  it 'does not create an offense on send with no args' do
    expect_no_offenses(<<~RUBY)
      let(:builds) { table(:ci_builds) }
      let(:build) { builds.create!(project_id: project.id) }
      let(:security_scan) do
        security_scans.create!(
          build_id: build.id
        )
      end
    RUBY
  end

  it_behaves_like 'an offensive factory call', ''
  it_behaves_like 'an offensive factory call', 'FactoryBot.'
end
