# frozen_string_literal: true

class Suggestion < ApplicationRecord
  belongs_to :note, inverse_of: :suggestions
  validates :note, presence: true
  validates :commit_id, presence: true, if: :applied?

  delegate :original_position, :position, :noteable, :latest_diff_file,
    to: :note

  scope :active, -> { where(outdated: false) }

  class << self
    def calculate_from_line(line, above)
      # If what the content of the blob has between the
      # top..commented-line is less than @above, use it instead.
      real_above = [line - 1, above].min

      line - real_above
    end

    def calculate_to_line(line, below)
      line + below
    end

    def from_content(diff_file, from_line, to_line)
      diff_file.new_blob_lines_between(from_line, to_line).join
    end
  end

  def project
    noteable.source_project
  end

  def branch
    noteable.source_branch
  end

  def file_path
    position.file_path
  end

  def diff_lines
    Gitlab::Diff::SuggestionDiff.new(self).diff_lines
  end

  def from_line
    self.class.calculate_from_line(target_line, lines_above.to_i)
  end

  def to_line
    self.class.calculate_to_line(target_line, lines_below.to_i)
  end

  # `from_line_index` and `to_line_index` represents diff/blob line numbers in
  # index-like way (N-1).
  def from_line_index
    from_line - 1
  end

  def to_line_index
    to_line - 1
  end

  # Returns true if the suggestion is eligible to be outdated or not.
  # Obs: This information is cached on `outdated`, avoid calling on
  # iterations.
  def outdatable?
    return true unless latest_diff_file

    from_content !=
      self.class.from_content(latest_diff_file, from_line, to_line)
  end

  def appliable?
    return false unless note.supports_suggestion?

    !applied? &&
      !outdated? &&
      noteable.opened? &&
      different_content? &&
      note.active?
  end

  private

  def target_line
    position.new_line
  end

  def different_content?
    from_content != to_content
  end
end
