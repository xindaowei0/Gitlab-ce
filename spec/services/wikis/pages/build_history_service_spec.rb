# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Wikis::Pages::BuildHistoryService, feature_category: :wiki do
  subject(:service) do
    described_class.new(container: project, current_user: user, params: { page: page, commits: page.versions })
  end

  let(:project) { create(:project) }
  let(:user) { create(:user, owner_of: project) }
  let(:page) { create(:wiki_page, container: project) }

  describe '#execute', :aggregate_failures do
    subject(:execute) { service.execute }

    it { is_expected.to be_success }

    it 'returns commits and follows renames' do
      page.wiki.create_wiki_repository
      repository = page.wiki.repository

      unless repository.ls_files('master').include?(page.path)
        repository.create_file(user, page.path, 'content', branch_name: 'master', message: 'init')
      end

      repository.update_file(user, page.path, 'content1', branch_name: 'master', message: 'baz')
      repository.update_file(
        user,
        'new-path.md',
        'content1',
        previous_path: page.path,
        branch_name: 'master', message: 'baz2'
      )
      repository.update_file(user, 'new-path.md', 'content2', branch_name: 'master', message: 'baz3')
      repository.update_file(
        user,
        page.path,
        'content2',
        previous_path: 'new-path.md',
        branch_name: 'master',
        message: 'baz4'
      )

      expect(execute[:history_entries].size).to eq(5)
    end
  end
end
