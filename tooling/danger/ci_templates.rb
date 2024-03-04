# frozen_string_literal: true

module Tooling
  module Danger
    module CiTemplates
      CI_CD_TEMPLATE_MESSAGE = <<~MSG
        This merge request requires a CI/CD Template review. To make sure these
            changes are reviewed, take the following steps:

            1. Ensure the merge request has the ~"ci::templates" label.
            If the merge request modifies CI/CD Template files, Danger will do this for you.
            1. Prepare your MR for a CI/CD Template review according to the
            [template development guide](https://docs.gitlab.com/ee/development/cicd/templates.html).
            1. Assign and `@` mention the CI/CD Template reviewer suggested by Reviewer Roulette.
      MSG

      CI_CD_TEMPLATE_FILES_MESSAGE = <<~MSG
            The following files require a review from the CI/CD Templates maintainers:
      MSG

      CI_CD_TEMPLATE_MODIFIED_WARNING = <<~MSG
        This merge request adds or changes templates, please consider updating the corresponding
        [Gitlab Component](https://gitlab.com/components).
      MSG

      def changes
        helper.changes_by_category[:ci_template]
      end

      def check!
        return unless helper.ci?

        template_paths_to_review = helper.changes

        if helper.mr_labels.include?('ci::templates') || template_paths_to_review.any?
          message('This merge request adds or changes files that require a ' \
                  'review from the CI/CD Templates maintainers.')

          markdown(CI_CD_TEMPLATE_MESSAGE)

          if template_paths_to_review.any?
            if helper.markdown_list(template_paths_to_review)
              markdown(CI_CD_TEMPLATE_FILES_MESSAGE + helper.markdown_list(template_paths_to_review))
            else
              markdown(CI_CD_TEMPLATE_FILES_MESSAGE)
            end
          end
        end

        check_for_modified_ci_templates
      end

      def check_for_modified_ci_templates
        return unless helper.ci? && helper.changes.any?

        warn(CI_CD_TEMPLATE_MODIFIED_WARNING)
      end
    end
  end
end
