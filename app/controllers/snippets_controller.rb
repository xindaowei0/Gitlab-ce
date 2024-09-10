# frozen_string_literal: true

class SnippetsController < Snippets::ApplicationController
  include SnippetsActions
  include PreviewMarkdown
  include ToggleAwardEmoji
  include SpammableActions::AkismetMarkAsSpamAction

  before_action :snippet, only: [:show, :edit, :raw, :toggle_award_emoji, :mark_as_spam]

  before_action :authorize_create_snippet!, only: :new
  before_action :authorize_read_snippet!, only: [:show, :raw]
  before_action :authorize_update_snippet!, only: :edit

  skip_before_action :authenticate_user!, only: [:index, :show, :raw]

  layout :determine_layout

  def index
    redirect_to(current_user ? dashboard_snippets_path : explore_snippets_path)
  end

  def new
    @snippet = PersonalSnippet.new

    render inertia: 'Snippets/New', props: {
      selectedLevel: 'asf',
      project_path: @snippet.project&.full_path,
      snippet_gid: @snippet.new_record? ? '' : @snippet.to_global_id,
      'markdown-preview-path': '', # preview_markdown_path(parent),
      'markdown-docs-path': help_page_path('user/markdown'),
      'visibility-help-link': help_page_path("user/public_access"),
      visibility_levels: helpers.available_visibility_levels(@snippet),
      selected_level: helpers.snippets_selected_visibility_level(helpers.available_visibility_levels(@snippet),
        @snippet.visibility_level),
      multiple_levels_restricted: helpers.multiple_visibility_levels_restricted?
    }
  end

  protected

  alias_method :awardable, :snippet
  alias_method :spammable, :snippet

  def spammable_path
    snippet_path(@snippet)
  end

  def determine_layout
    if action_name == 'show' && @snippet.author != current_user
      'explore'
    else
      'snippets'
    end
  end
end
