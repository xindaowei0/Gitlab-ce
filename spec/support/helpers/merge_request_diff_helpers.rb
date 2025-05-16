# frozen_string_literal: true

module MergeRequestDiffHelpers
  # Raised when scrolling to page end fails to find an element
  PageEndReached = Class.new(StandardError)

  # Selectors & constants
  LINE_CONTENT_SELECTOR = '.line_content'
  LINE_NUM_SELECTOR     = '.diff-line-num'
  ADD_NOTE_BUTTON       = '.js-add-diff-note-button'
  DISCUSSION_FORM       = '.js-discussion-note-form'
  SCROLL_STEP_RATIO     = 0.8
  BOTTOM_TOLERANCE      = 5

  # Public API

  # Adds a draft comment on a diff line and starts/adds to review
  def add_diff_line_draft_comment(comment, line_holder, diff_side = nil)
    click_diff_line(line_holder, diff_side)
    within(DISCUSSION_FORM) do
      fill_in('note_note', with: comment)
      click_review_button
    end
  end

  # Finds a diff-line-target, scrolls it into view, hovers, and clicks the note button
  def click_diff_line(line_holder, diff_side = nil)
    components = get_line_components(line_holder, diff_side)
    scroll_to_element(line_holder)

    components[:num].hover
    components[:num].find(ADD_NOTE_BUTTON).click
  end

  # Fast finder: direct find + scroll without waiting
  # then fallback to incremental scroll if needed
  def find_by_scrolling(selector, **options)
    # Try fast path first: direct find with minimal wait
    begin
      # Use short wait time to quickly check if element exists
      element = find(selector, **options.merge(wait: 0.1))

      # If element exists, scroll directly to it
      scroll_to_element(element)
      return element
    rescue Capybara::ElementNotFound
      # Element not in DOM or needs more wait time, continue to scrolling approach
    end

    # Reset to top and prepare for scroll search
    page.execute_script('window.scrollTo(0,0)')

    # Get document dimensions for scrolling
    doc_height = evaluate_script('document.body.scrollHeight')

    # Calculate optimal chunk size with slight adjustment for better stability
    chunk = viewport_dimensions[:height] * SCROLL_STEP_RATIO

    # Track current position
    pos = 0

    # Track failed attempts to avoid infinite loops
    failed_attempts = 0
    max_attempts = (doc_height / chunk).ceil * 2 # Double the theoretical max just to be safe

    while pos < doc_height && failed_attempts < max_attempts
      # Quick check if we've reached the end
      break if page_end?

      # Try to find element at current position
      begin
        element = find(selector, **options.merge(wait: 0))
        scroll_to_element(element)
        return element
      rescue Capybara::ElementNotFound
        # Move to next chunk
        pos += chunk
        page.execute_script("window.scrollBy(0, #{chunk})")
        failed_attempts += 1

        # Small wait for any dynamic content to load
        sleep 0.02 if (failed_attempts % 5).zero?
      end
    end

    # Final attempt with longer wait time
    begin
      element = find(selector, **options.merge(wait: 1.0))
      scroll_to_element(element)
      element
    rescue Capybara::ElementNotFound
      raise PageEndReached, "Failed to find any elements matching '#{selector}' by scrolling. Page end reached."
    end
  end

  # Scrolls an element into the center of the viewport using native browser function
  def scroll_to_element(element)
    execute_script(
      'arguments[0].scrollIntoView({ block: "center", inline: "nearest", behavior: "auto" });',
      element.native
    )
  end
  alias_method :scroll_to_elements_bottom, :scroll_to_element

  private

  # Memoized viewport dimensions
  def viewport_dimensions
    w = evaluate_script('window.innerWidth || document.documentElement.clientWidth')
    h = evaluate_script('window.innerHeight || document.documentElement.clientHeight')

    { width: w, height: h }
  end

  # Checks visibility within viewport
  def within_viewport?(element)
    width = viewport_dimensions[:width]
    height = viewport_dimensions[:height]

    evaluate_script(<<~JS, element.native)
      (function(el, vw, vh) {
        var r = el.getBoundingClientRect();
        return r.bottom >= 0 && r.right >= 0 && r.top <= vh && r.left <= vw;
      })(arguments[0], #{width}, #{height});
    JS
  end

  # Checks whether we've reached the bottom of the page (with tolerance)
  def page_end?
    evaluate_script("(window.innerHeight + window.scrollY) >= document.body.offsetHeight - #{BOTTOM_TOLERANCE}")
  end

  # Chooses inline vs parallel diff components
  def get_line_components(line_holder, diff_side)
    diff_side ? get_parallel_line_components(line_holder, diff_side) : get_inline_line_components(line_holder)
  end

  # Finds the first content & line number for inline diffs
  def get_inline_line_components(line_holder)
    {
      content: line_holder.find(LINE_CONTENT_SELECTOR, match: :first),
      num: line_holder.find(LINE_NUM_SELECTOR, match: :first)
    }
  end

  # Finds the content & number for parallel diffs by side
  def get_parallel_line_components(line_holder, diff_side)
    # Use data-testid attributes to scope left/right cells directly
    side_key = diff_side.to_s == 'left' ? 'left' : 'right'
    cell = line_holder.find("[data-testid='#{side_key}-side']", match: :first)

    {
      content: cell.find(LINE_CONTENT_SELECTOR, match: :first),
      num: cell.find(LINE_NUM_SELECTOR, match: :first)
    }
  end

  # Clicks the appropriate review button
  def click_review_button
    find_button('Start a review', match: :first, wait: 0.1).click
  rescue Capybara::ElementNotFound
    click_button('Add to review')
  end
end
