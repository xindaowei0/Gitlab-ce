# frozen_string_literal: true

# rubocop:disable Style/SymbolProc -- Avoid a `ArgumentError: wrong number of arguments (given 1, expected 0)` error
module RapidDiffs
  class NoteEntity < ProjectNoteEntity
    include RequestAwareEntity

    expose :id do |note|
      note.id.to_s
    end
    expose :type
    expose :author, using: NoteUserEntity
    expose :created_at
    expose :updated_at
    expose :system?, as: :system
    expose :confidential?, as: :confidential
    expose :internal
    expose :imported?, as: :imported
    expose :imported_from
    expose :note do |note|
      note_presenter(note).note
    end
    expose :note_html do |note|
      note_presenter(note).note_html
    end
    expose :last_edited_at, if: ->(note, _) { note.edited? }
    expose :last_edited_by, using: NoteUserEntity, if: ->(note, _) { note.edited? }
    expose :current_user do
      expose :can_edit do |note|
        can?(current_user, :admin_note, note)
      end
      expose :can_award_emoji do |note|
        can?(current_user, :award_emoji, note)
      end
    end
    expose :is_noteable_author do |note|
      note.noteable_author?(note.noteable)
    end
    expose :discussion_id do |note|
      note.discussion_id
    end
    expose :emoji_awardable?, as: :emoji_awardable
    expose :award_emoji, using: AwardEmojiEntity
    expose :report_abuse_path do |_note|
      add_category_abuse_reports_path
    end
    expose :noteable_note_url do |note|
      Gitlab::UrlBuilder.build(note)
    end
    expose :human_access, if: ->(note, _) { note.project.present? && note.author.present? } do |note|
      note.project.team.human_max_access(note.author.id)
    end
    expose :is_contributor do |note|
      note.contributor?
    end
    expose :project_name, if: ->(note, _) { note.project.present? } do |note|
      note.project.name
    end
    expose :toggle_award_path, if: ->(note, _) { note.project.present? } do |note|
      toggle_award_emoji_project_note_path(note.project, note.id)
    end
    expose :path, if: ->(note, _) { note.project.present? } do |note|
      project_note_path(note.project, note.id)
    end

    private

    def current_user
      request.current_user
    end

    def note_presenter(note)
      NotePresenter.new(note, current_user: current_user) # rubocop: disable CodeReuse/Presenter -- Directly instantiate NotePresenter because we don't have presenters for all subclasses of Note
    end
  end
end
# rubocop:enable Style/SymbolProc -- Avoid a `ArgumentError: wrong number of arguments (given 1, expected 0)` error
