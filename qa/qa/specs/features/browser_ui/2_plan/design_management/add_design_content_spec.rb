# frozen_string_literal: true

module QA
  RSpec.describe 'Plan', feature_category: :portfolio_management, feature_flag: {
    name: :work_item_view_for_issues
  } do
    describe 'Design Management' do
      let(:design_filename) { 'banana_sample.gif' }
      let(:design) { Runtime::Path.fixture('designs', design_filename) }
      let(:annotation) { "This design is great!" }

      let(:issue) do
        create(
          :issue,
          project: create(:project, group: create(:group, path: "design-management-#{SecureRandom.hex(4)}"))
        )
      end

      before do
        Runtime::Feature.enable(:work_item_view_for_issues)
        Flow::Login.sign_in
      end

      it 'user adds a design and annotates it',
        testcase: 'https://gitlab.com/gitlab-org/gitlab/-/quality/test_cases/347822' do
        issue.visit!(skip_spinner_check: false)

        Page::Project::WorkItem::Show.perform do |issue|
          issue.add_design(design)
          issue.click_design(design_filename)
          issue.add_annotation(annotation)

          expect(issue).to have_annotation(annotation)
        end
      end
    end
  end
end
