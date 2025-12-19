# frozen_string_literal: true

require 'spec_helper'
require './keeps/quarantine_top_flaky_test_files'

RSpec.describe Keeps::QuarantineTopFlakyTestFiles, feature_category: :tooling do
  let(:keep) { described_class.new }
  let(:gitlab_api_helper) { instance_double(Keeps::Helpers::GitlabApiHelper) }
  let(:tmp_dir) { Dir.mktmpdir }
  let(:spec_file_path) { File.join(tmp_dir, 'spec/models/user_spec.rb') }

  before do
    allow(keep).to receive(:gitlab_api_helper).and_return(gitlab_api_helper)
    FileUtils.mkdir_p(File.dirname(spec_file_path))
  end

  after do
    FileUtils.remove_entry(tmp_dir)
  end

  describe '#each_identified_change' do
    let(:flaky_test_file_issue) do
      {
        'web_url' => 'https://gitlab.com/gitlab-org/gitlab/-/issues/54321',
        'description' => <<~DESC
          | Spec file | spec/models/user_spec.rb |
        DESC
      }
    end

    let(:spec_content) do
      <<~RUBY
        # frozen_string_literal: true

        RSpec.describe User do
          it 'creates a new user' do
            expect(User.create).to be_valid
          end
        end
      RUBY
    end

    before do
      File.write(spec_file_path, spec_content)
      allow(File).to receive(:expand_path).and_call_original
      allow(File).to receive(:expand_path).with("../spec/models/user_spec.rb", anything).and_return(spec_file_path)

      allow(gitlab_api_helper).to receive(:query_api) do |_url, &block|
        block.call(flaky_test_file_issue)
      end
    end

    it 'yields a change for valid flaky test file issues' do
      changes = []
      keep.each_identified_change { |change| changes << change }

      expect(changes.size).to eq(1)
      expect(changes.first).to be_a(Gitlab::Housekeeper::Change)
      expect(changes.first.context[:flaky_test_file_issue]).to eq(flaky_test_file_issue)
      expect(changes.first.identifiers).to eq(['QuarantineTopFlakyTestFiles', 'spec/models/user_spec.rb'])
    end
  end

  describe '#make_change!' do
    let(:flaky_test_file_issue) do
      {
        'web_url' => 'https://gitlab.com/gitlab-org/gitlab/-/issues/54321',
        'description' => <<~DESC
          | Spec file | spec/models/user_spec.rb |
          spec/models/user_spec.rb:4
        DESC
      }
    end

    let(:spec_content) do
      <<~RUBY
        # frozen_string_literal: true

        RSpec.describe User do
          it 'creates a new user' do
            expect(User.create).to be_valid
          end
        end
      RUBY
    end

    let(:change) do
      Gitlab::Housekeeper::Change.new.tap do |c|
        c.context = { flaky_test_file_issue: flaky_test_file_issue }
        c.identifiers = ['QuarantineTopFlakyTestFiles', 'spec/models/user_spec.rb']
      end
    end

    before do
      File.write(spec_file_path, spec_content)
      allow(File).to receive(:expand_path).and_call_original
      allow(File).to receive(:expand_path).with("../spec/models/user_spec.rb", anything).and_return(spec_file_path)

      allow(::Gitlab::Housekeeper::Shell).to receive(:rubocop_autocorrect)
    end

    it 'quarantines the flaky test file and constructs the change' do
      keep.make_change!(change)

      updated_content = File.read(spec_file_path)
      expect(updated_content).to include(
        "quarantine: { issue: 'https://gitlab.com/gitlab-org/gitlab/-/issues/54321', type: 'flaky' }"
      )

      expect(change.title).to eq('Quarantine flaky user_spec.rb')
      expect(change.changed_files).to eq(['spec/models/user_spec.rb'])
      expect(change.labels).to include('quarantine', 'quarantine::flaky')
      expect(change.description).to include('spec/models/user_spec.rb')
      expect(change.description).to include(flaky_test_file_issue['web_url'])
    end
  end

  describe '#update_file_content_per_test' do
    context 'when test uses it_behaves_like' do
      let(:spec_content) do
        <<~RUBY
          # frozen_string_literal: true

          RSpec.describe User do
            context 'when user is valid' do
              it_behaves_like 'a valid user' do
              end
            end
          end
        RUBY
      end

      let(:flaky_test_file_issue) do
        { 'web_url' => 'https://gitlab.com/gitlab-org/gitlab/-/issues/54321' }
      end

      before do
        File.write(spec_file_path, spec_content)
      end

      it 'adds quarantine metadata to shared example' do
        failing_tests = ['spec/models/user_spec.rb:5']
        result = keep.send(:update_file_content_per_test, spec_file_path, flaky_test_file_issue, failing_tests)

        expect(result).to include(
          "quarantine: { issue: 'https://gitlab.com/gitlab-org/gitlab/-/issues/54321', type: 'flaky' }"
        )
      end
    end
  end

  describe '#find_quarantine_line_for_it_example' do
    it 'finds the line ending with "do\\n" starting from test_line' do
      file_lines = [
        "RSpec.describe User do\n",
        "  it 'creates a new user' do\n",
        "    expect(User.create).to be_valid\n",
        "  end\n",
        "end\n"
      ]

      result = keep.send(:find_quarantine_line_for_it_example, file_lines, 1)

      expect(result).to eq(1)
    end

    it 'returns nil if quarantine already exists' do
      file_lines = [
        "RSpec.describe User do\n",
        "  it 'creates a new user', quarantine: { issue: 'url', type: 'flaky' } do\n",
        "    expect(User.create).to be_valid\n",
        "  end\n",
        "end\n"
      ]

      result = keep.send(:find_quarantine_line_for_it_example, file_lines, 1)

      expect(result).to be_nil
    end

    it 'returns nil if no line ending with "do\\n" is found within check_lines' do
      file_lines = [
        "RSpec.describe User do\n",
        "  it 'creates a new user'\n",
        "    expect(User.create).to be_valid\n",
        "  end\n",
        "end\n"
      ]

      result = keep.send(:find_quarantine_line_for_it_example, file_lines, 1, check_lines: 2)

      expect(result).to be_nil
    end
  end

  describe '#find_quarantine_line_for_shared_example' do
    it 'finds the line ending with "do\\n" at or after context line' do
      file_lines = [
        "RSpec.describe User do\n",
        "  context 'when user is valid' do\n",
        "    it_behaves_like 'a valid user' do\n",
        "      expect(user).to be_valid\n",
        "    end\n",
        "  end\n",
        "end\n"
      ]

      # test_line is 2 (it_behaves_like line), finds context at 1, then searches forward from 1
      # Line 1 ends with "do\n" so returns 1
      result = keep.send(:find_quarantine_line_for_shared_example, file_lines, 2)

      expect(result).to eq(1)
    end

    it 'returns nil if quarantine already exists' do
      file_lines = [
        "RSpec.describe User do\n",
        "  context 'when user is valid', quarantine: { issue: 'url', type: 'flaky' } do\n",
        "    it_behaves_like 'a valid user' do\n",
        "      expect(user).to be_valid\n",
        "    end\n",
        "  end\n",
        "end\n"
      ]

      # test_line is 2, context_line will be 1, then line 1 has quarantine so returns nil
      result = keep.send(:find_quarantine_line_for_shared_example, file_lines, 2)

      expect(result).to be_nil
    end

    it 'returns nil if no line ending with "do\\n" is found within check_lines' do
      file_lines = [
        "RSpec.describe User do\n",
        "  context 'when user is valid'\n",
        "    it_behaves_like 'a valid user'\n",
        "      expect(user).to be_valid\n",
        "    end\n",
        "  end\n",
        "end\n"
      ]

      # test_line is 2, context_line will be 1, then searches forward from 1
      # Line 1 doesn't end with "do\n", and with check_lines: 1, only checks line 1
      result = keep.send(:find_quarantine_line_for_shared_example, file_lines, 2, check_lines: 1)

      expect(result).to be_nil
    end
  end
end
