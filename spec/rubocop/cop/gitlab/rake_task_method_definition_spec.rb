# frozen_string_literal: true

require 'rubocop_spec_helper'
require_relative '../../../../rubocop/cop/gitlab/rake_task_method_definition'

RSpec.describe RuboCop::Cop::Gitlab::RakeTaskMethodDefinition, :aggregate_failures, feature_category: :shared do
  subject(:cop) { described_class.new }

  let(:source_file) { 'foo.rake' }

  before do
    allow(cop).to receive(:processed_source).and_return(
      instance_double(
        RuboCop::ProcessedSource,
        file_path: source_file
      )
    )
  end

  context 'in a rake file' do
    it 'flags a method definition without a namespace prefix' do
      expect_offense(<<~CODE)
        namespace :gitlab do
          namespace :elastic do
            def task_executor_service
            ^^^^^^^^^^^^^^^^^^^^^^^^^ Methods defined in rake tasks share the same namespace and can cause collisions. Either use unique method names with a namespace prefix or define your methods in a module like RakeTask::Namespace.
              Search::RakeTaskExecutorService.new(logger: stdout_logger)
            end
          end
        end
      CODE
    end

    it 'flags a private method definition without a namespace prefix' do
      expect_offense(<<~CODE)
        namespace :gitlab do
          namespace :elastic do
            private
        #{'    '}
            def task_executor_service
            ^^^^^^^^^^^^^^^^^^^^^^^^^ Methods defined in rake tasks share the same namespace and can cause collisions. Either use unique method names with a namespace prefix or define your methods in a module like RakeTask::Namespace.
              Search::RakeTaskExecutorService.new(logger: stdout_logger)
            end
          end
        end
      CODE
    end

    it 'does not flag a method with a namespace prefix' do
      expect_no_offenses(<<~CODE)
        namespace :gitlab do
          namespace :elastic do
            def elastic_task_executor_service
              Search::RakeTaskExecutorService.new(logger: stdout_logger)
            end
          end
        end
      CODE
    end

    it 'flags a method with task_ prefix' do
      expect_offense(<<~CODE)
        namespace :gitlab do
          namespace :elastic do
            def task_executor
            ^^^^^^^^^^^^^^^^ Methods defined in rake tasks share the same namespace and can cause collisions. Either use unique method names with a namespace prefix or define your methods in a module like RakeTask::Namespace.
              'executor'
            end
          end
        end
      CODE
    end

    it 'does not flag methods defined in a module' do
      expect_no_offenses(<<~CODE)
        module RakeTask
          module Elastic
            def self.task_executor_service
              Search::RakeTaskExecutorService.new(logger: stdout_logger)
            end
          end
        end

        namespace :gitlab do
          namespace :elastic do
            task info: :environment do
              RakeTask::Elastic.task_executor_service.execute(:info)
            end
          end
        end
      CODE
    end
  end

  context 'in a non-rake file' do
    let(:source_file) { 'foo.rb' }

    it 'does not flag a method definition' do
      expect_no_offenses(<<~CODE)
        module Foo
          def task_executor_service
            Search::RakeTaskExecutorService.new(logger: stdout_logger)
          end
        end
      CODE
    end
  end
end
