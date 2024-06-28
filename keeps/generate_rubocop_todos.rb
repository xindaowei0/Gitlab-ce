# frozen_string_literal: true

require_relative 'helpers/roulette'

module Keeps
  # This is an implementation of ::Gitlab::Housekeeper::Keep.
  # This regenerates the `.rubocop_todo` files to avoid reintroduced the RuboCop offenses.
  #
  # You can run it individually with:
  #
  # ```
  # bundle exec gitlab-housekeeper -d -k Keeps::GenerateRubocopTodos
  # ```
  class GenerateRubocopTodos < ::Gitlab::Housekeeper::Keep
    TITLE = "Regenerate rubocop todo files"
    DESCRIPTION =
      <<~MARKDOWN
        Due to code changes, some RuboCop offenses get automatically fixed over time. To avoid reintroducing these
        offenses, we periodically regenerate the `.rubocop_todo` files.

        While reviewing this merge request make sure:

          1. The files are only added, renamed or removed from the todo lists or the comments are updated and there
             should be no other changes.
          2. **rubocop**, **haml-lint**, and **haml-lint** jobs pass.

        Read more about this [automation here](https://docs.gitlab.com/ee/development/rubocop_development_guide.html#periodically-generating-rubocop-todo-files).

        If you have any questions, feel free to reach out in the `#f_rubocop` channel on Slack.
      MARKDOWN

    def each_change
      generate_rubocop_todos
      yield(prepare_change)
    end

    private

    def generate_rubocop_todos
      Gitlab::Application.load_tasks
      Rake::Task["rubocop:todo:generate"].invoke
    end

    def prepare_change
      ::Gitlab::Housekeeper::Change.new.tap do |change|
        change.title = TITLE
        change.description = DESCRIPTION
        change.labels = labels
        change.identifiers = change_identifiers
        change.changed_files = ['.rubocop_todo']
        change.reviewers = [reviewer]
      end
    end

    def labels
      [
        'Engineering Productivity',
        'backend',
        'maintenance::workflow'
      ]
    end

    def change_identifiers
      date = Date.current
      [self.class.name.demodulize, date.year.to_s, date.month.to_s]
    end

    def reviewer
      roulette.random_reviewer_for('reviewer::backend')
    end

    def roulette
      @roulette ||= Keeps::Helpers::Roulette.new
    end
  end
end
