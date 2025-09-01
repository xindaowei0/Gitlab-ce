# frozen_string_literal: true

require 'spec_helper'

module TwCodeOwnerSpecHelper
  def stub_files(files)

    glob_stubber = allow(Dir).to receive(:glob).with(Rails.root.join('doc/**/*.md'))
    files.each do |path, metadata|
      glob_stubber = glob_stubber.and_yield(path)
      allow(YAML).to receive(:load_file).with(path).and_return(metadata)
    end
  end

  def expect_codeowners(previous_content, expected_content)
    codeowners_path = Rails.root.join('.gitlab/CODEOWNERS')
    allow(File).to receive(:read).and_call_original
    allow(File).to receive(:read).with(codeowners_path).and_return(previous_content)

    expect(File).to receive(:write).with(codeowners_path, expected_content)
  end
end

RSpec.describe 'tw:codeowners', :silence_stdout, feature_category: :gitlab_docs do
  include TwCodeOwnerSpecHelper

  before do
    Rake.application.rake_require 'tasks/gitlab/tw/codeowners'
  end

  it 'updates the codeowners file' do
    stub_files({
                 '/test/file1.md' => { 'group' => 'Tutorials' },
                 '/test/file2.md' => { 'group' => 'Import' },
                 '/test/file3.md' => { 'group' => 'Tutorials' },
                 '/test/nested/file4.md' => { 'group' => 'Tutorials' },
               })

    expect_codeowners(<<~PREVIOUS, <<~EXPECTED)
      [Documentation Pages]
      # Begin rake-managed-docs-block
      /not_existing_file.md
      # End rake-managed-docs-block
    PREVIOUS
      [Documentation Pages]
      # Begin rake-managed-docs-block
      /test/ @gl-docsteam
      /test/file2.md @ashrafkhamis
      # End rake-managed-docs-block
    EXPECTED

    expect { run_rake_task('tw:codeowners') }.to output("✓ CODEOWNERS updated\n").to_stdout
  end

  it 'outputs if codeowners are already up to date' do
    stub_files({})

    expect_codeowners(<<~PREVIOUS, <<~EXPECTED)
      [Documentation Pages]
      # Begin rake-managed-docs-block
      # End rake-managed-docs-block
    PREVIOUS
      [Documentation Pages]
      # Begin rake-managed-docs-block
      # End rake-managed-docs-block
    EXPECTED

    expect { run_rake_task('tw:codeowners') }.to output("~ CODEOWNERS already up to date\n").to_stdout
  end

  it 'mentions files with missing metadata' do
    stub_files({ 'file1.md' => {} })

    expect_codeowners(<<~PREVIOUS, <<~EXPECTED)
      [Documentation Pages]
      # Begin rake-managed-docs-block
      # End rake-managed-docs-block
    PREVIOUS
      [Documentation Pages]
      # Begin rake-managed-docs-block
      # End rake-managed-docs-block
    EXPECTED

    expect { run_rake_task('tw:codeowners') }.to output("~ CODEOWNERS already up to date\n\n✘ Files with missing metadata found:\nfile1.md\n").to_stdout
  end
end
