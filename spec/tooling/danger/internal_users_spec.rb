# frozen_string_literal: true

require 'fast_spec_helper'
require 'gitlab/dangerfiles/spec_helper'

require_relative '../../../tooling/danger/internal_users'
require_relative '../../../tooling/danger/project_helper'

RSpec.describe Tooling::Danger::InternalUsers, feature_category: :tooling do
  include_context "with dangerfile"

  let(:fake_danger) { DangerSpecHelper.fake_danger.include(described_class) }
  let(:fake_project_helper) { instance_double(Tooling::Danger::ProjectHelper) }
  let(:mock_internal_users) { fake_danger.new(helper: fake_helper) }

  before do
    allow(mock_internal_users).to receive(:project_helper).and_return(fake_project_helper)
  end

  describe '#bot_behavior_changed?' do
    using RSpec::Parameterized::TableSyntax
    worker_file = 'app/workers/projects/inactive_projects_deletion_cron_worker.rb'
    where(:changed_files, :docs_updated, :expected_result) do
      ['lib/users/internal.rb']    | false | true
      ['lib/users/internal.rb']    | true  | false
      ['some/other/file.rb']       | false | false
      [worker_file]                | false | true
    end

    with_them do
      before do
        allow(fake_helper).to receive(:all_changed_files)
          .and_return(docs_updated ? [*changed_files, described_class::DOCS_PATH] : changed_files)
        allow(fake_project_helper).to receive(:file_lines)
          .and_return(changed_files.first == worker_file ? 'Users::Internal.admin_bot' : nil)
      end

      it 'returns the correct result' do
        expect(mock_internal_users.bot_behavior_changed?).to eq(expected_result)
      end
    end
  end
end
