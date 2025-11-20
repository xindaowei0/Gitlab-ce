# frozen_string_literal: true

require 'gitlab-http'

require_relative 'helpers/groups'

Gitlab::HTTP_V2.configure do |config|
  config.allowed_internal_uris = []
  config.log_exception_proc = ->(exception, extra_info) do
    p exception
    p extra_info
  end
  config.silent_mode_log_info_proc = ->(message, http_method) do
    p message
    p http_method
  end
  config.log_with_level_proc = ->(log_level, message_params) do
    p log_level
    p message_params
  end
end

module Keeps
  # This is an implementation of a ::Gitlab::Housekeeper::Keep.
  # This keep will fetch any `test` + `failure::flaky-test` + `flakiness::3` issues,
  # without the `QA`, `quarantine`, or `fix-attempted` labels and create MRs assigned
  # to team members to fix them using Duo.
  #
  # You can run it individually with:
  #
  # ```
  # gdk start db
  # bundle exec gitlab-housekeeper -d \
  #   -k Keeps::FixFlakyTests
  # ```
  class FixFlakyTests < ::Gitlab::Housekeeper::Keep
    MINIMUM_REMAINING_RATE = 25
    QUERY_URL_TEMPLATE = "https://gitlab.com/api/v4/projects/69718754/issues/?order_by=updated_at&state=opened&labels[]=test&labels[]=failure::flaky-test&labels[]=flakiness::3&not[labels][]=QA&not[labels][]=quarantine&not[labels][]=fix-attempted&per_page=20"
    # https://rubular.com/r/OoeQIEwPkL1m7E
    EXAMPLE_LINE_REGEX = /\bit (?<description_and_metadata>[\w'",: \#\{\}]*(?:,\n)?[\w\'",: ]+?) do$/m

    def each_identified_change
      query_url = flakiness_3_issues_query_url

      each_flakiness_3_issue(query_url) do |flaky_issue|
        next unless valid_flaky_issue?(flaky_issue)

        change = ::Gitlab::Housekeeper::Change.new
        change.context = { flaky_issue: flaky_issue }
        change.identifiers = build_identifiers(flaky_issue)
        yield(change)
      end
    end

    def make_change!(change)
      flaky_issue = change.context[:flaky_issue]
      prepare_change(change, flaky_issue)
    end

    private

    def groups_helper
      @groups_helper ||= ::Keeps::Helpers::Groups.new
    end

    def flakiness_3_issues_query_url
      QUERY_URL_TEMPLATE
    end

    def valid_flaky_issue?(flaky_issue)
      match = flaky_issue['description'].match(%r{\| File URL \| \[`(?<filename>[\w\/\.]+)#L(?<line_number>\d+)`\]})
      return false unless match

      filename = match[:filename]
      line_number = match[:line_number].to_i - 1

      match = flaky_issue['description'].match(%r{\| Description \| (?<description>.+) \|})
      return false unless match

      file = File.expand_path("../#{filename}", __dir__)

      unless File.exist?(file)
        puts "#{file} does not exist! Skipping"
        return false
      end

      full_file_content = File.read(file)
      file_lines = full_file_content.lines
      test_line = file_lines[line_number]

      unless test_line
        puts "#{file} doesn't have a line #{line_number}! Skipping."
        return false
      end

      unless test_line.match?(EXAMPLE_LINE_REGEX)
        puts "Line #{line_number} of #{file} doesn't match #{EXAMPLE_LINE_REGEX}! See the line content:"
        puts "```\n#{test_line}\n```"
        puts "Skipping."
        return false
      end

      true
    end

    def build_identifiers(flaky_issue)
      match = flaky_issue['description'].match(%r{\| File URL \| \[`(?<filename>[\w\/\.]+)#L(?<line_number>\d+)`\]})
      filename = match[:filename]
      line_number = match[:line_number]
      [self.class.name.demodulize, filename, line_number, flaky_issue['iid'].to_s]
    end

    def prepare_change(change, flaky_issue)
      match = flaky_issue['description'].match(%r{\| File URL \| \[`(?<filename>[\w\/\.]+)#L(?<line_number>\d+)`\]})
      filename = match[:filename]
      match[:line_number].to_i

      match = flaky_issue['description'].match(%r{\| Description \| (?<description>.+) \|})
      description = match[:description]

      # file = File.expand_path("../#{filename}", __dir__)
      # full_file_content = File.read(file)
      # file_lines = full_file_content.lines
      #
      # puts "Adding TODO comment for #{flaky_issue['web_url']} (#{description})"
      #
      # # Get the indentation of the test line
      # test_line = file_lines[line_number]
      # indentation = test_line[/^\s*/]
      #
      # # Create the comment lines to add
      # comment_lines = [
      #   "#{indentation}# TODO: Fix flaky test - #{flaky_issue['web_url']}\n",
      #   "#{indentation}# Use Duo Workflow to fix: https://gitlab.com/gitlab-org/gitlab/-/issues/570786#note_2877502832\n"
      # ]
      #
      # # Insert the comment above the test line
      # file_lines.insert(line_number, *comment_lines)
      #
      # File.write(file, file_lines.join)
      #
      # ::Gitlab::Housekeeper::Shell.rubocop_autocorrect(file)

      construct_change(change, filename, description, flaky_issue)
    end

    def construct_change(change, filename, description, flaky_issue)
      change.title = "Placeholder title for flaky test: #{description}"
      change.changed_files = [filename]
      change.description = <<~MARKDOWN
    This flaky test has reached `flakiness::3` severity and needs to be fixed.

    **Test Details:**
    - File: `#{filename}`
    - Description: #{description}
    - Issue: #{flaky_issue['web_url']}

    **What this MR does:**


    **Next steps:**

    Please use Duo to fix this flaky test by running the command from:

    ```
You are a Staff Engineer at GitLab with deep expertise in Ruby on Rails, RSpec, Capybara, and GitLab's test infrastructure.

This MR is created here already. I want you to follow these instructions, push to the branch of this MR, and then update
the description and title accordingly. Please remove the two comments in the initial commit

## Context & Resources

**Knowledge Base Available**: You have access to a comprehensive Flaky Test Knowledge Base built from 950 analyzed GitLab MRs containing:
- 20+ proven flaky test patterns with symptoms and solutions
- Component-specific guidance (Frontend, Backend, CI/CD, Database, GraphQL, API)
- Real MR examples for each pattern
- Common gotchas and prevention strategies

**Reference the Knowledge Base (KB) at:** https://gitlab.com/gitlab-org/gitlab/-/merge_requests/211532#note_2870920295

---

## Your Mission

Investigate this flaky test thoroughly and propose at least one validated, production-ready solution. Since this is FLAKY (fails rarely, not always), your solution must address non-determinism, not bugs that would fail 100% of the time.

---

## Phase 1: Symptom Identification & Pattern Matching

### 1.1 Analyze the Failure

**What failed:**
- Expected: [what test expected]
- Actual: [what actually happened]
- Difference: [values? order? presence? timing?]

### 1.2 Map to Knowledge Base Symptoms
Check the KB `symptom_to_patterns` section:
```
Which symptom matches?
- [ ] passes_alone_fails_suite
- [ ] expected_[A,B]_got_[B,A]
- [ ] element_not_found
- [ ] off_by_one_second
- [ ] stale_element_reference
- [ ] foreign_key_violation
- [ ] validation_failed
- [ ] n_plus_one_query_fail
- [ ] other: [describe]

KB suggested patterns for this symptom:
- [list patterns from KB]
```

### 1.3 Component Check
**Component:** [Frontend/Backend/CI/CD/Database/GraphQL/API]

**KB top patterns for this component:**
[List from KB component_specific section]

---

## Phase 2: Deep Understanding (No Solution Yet)

### 2.1 Test Purpose & Flow
**What is the 'it' block description testing?**
[The description tells you WHAT should work]

**Test flow:**
```
1. Setup (let/let_it_be/before blocks):
   - [what records/state created and WHEN]

2. Action (in 'it' block):
   - [what the test does]

3. Assertion:
   - expect([what]).to eq/match/have([what])
   - Given the 'it' description, which side (LHS or RHS) is the source of truth?
```

### 2.2 Identify the Non-Determinism
**Critical question:** What VARIES between passing and failing runs?
- Timing? (async operations)
- Order? (database queries, hash iteration)
- State? (shared objects, previous tests)
- Data? (random generation, factory sequences)
- External? (network, resources)

**Why is this FLAKY and not a consistent bug?**
[Explain the source of randomness/race condition]

### 2.3 Pattern Analysis (Use KB)
For your top 3 KB patterns that match:

**Pattern 1: [name from KB]**
- KB frequency: [X%]
- KB symptoms match: [yes/no - which ones?]
- KB red flags present: [list any you see in the code]
- KB diagnosis questions:
  * [question 1 from KB] → [your answer with evidence]
  * [question 2 from KB] → [your answer with evidence]
  * [question 3 from KB] → [your answer with evidence]
- Likelihood: HIGH/MEDIUM/LOW
- Reasoning: [why]

**Pattern 2:** [same structure]

**Pattern 3:** [same structure]

### 2.4 Code Validation (No Assumptions)
**Verify each assumption by checking actual code:**

Assumption: [e.g., "this uses let_it_be"]
- File: [path]
- Line: [number]
- Actual code: [quote it]
- Confirmed: ✅ / ❌

Assumption: [e.g., "this query has no ORDER BY"]
- File: [path]
- Line: [number]
- Actual code: [quote it]
- Confirmed: ✅ / ❌

**Critical:** Check every assumption you're making about how the code works.

---

## Phase 3: Solution Proposal

### 3.1 Selected Pattern & Root Cause
**Pattern from KB:** [name]
**Root Cause:** [one sentence]
**Mechanism:** [explain exactly HOW this causes flakiness step-by-step]

### 3.2 Proposed Solution(s)

**Solution 1** (from KB pattern approach):
```ruby
# Before (quote actual current code)
[exact current code from the file]

# After (your proposed fix)
[exact proposed code]
```

**Why this works:**
[Explain how this eliminates the non-determinism]

**KB Reference:**
- Pattern: [name]
- Solution approach: [approach name from KB]
- Similar MRs: [list from KB]
- Tradeoffs (from KB): [list pros/cons]

**Method verification:**
- [ ] wait_for_requests - exists in: [spec/support/helpers/...]
- [ ] match_array - RSpec built-in: [verified]
- [ ] [any method you use] - exists in: [where?]

**Solution 2** (if applicable):
[Same structure]

---

## Phase 4: Critical Self-Review

### 4.1 Assumption Validation
Review EVERY assumption you made:

1. "I assumed [X]"
   - Did I verify this in the code? ✅ / ❌
   - Evidence: [quote code or say "assumed without checking"]

2. "I assumed [Y]"
   - Did I verify this in the code? ✅ / ❌
   - Evidence: [quote code or say "assumed without checking"]

[List ALL assumptions]

### 4.2 Understanding Scrutiny
Review your understanding line-by-line:

**Statement:** "The test fails because [reason]"
- Is this supported by the actual error message? ✅ / ❌
- Is this supported by the code? ✅ / ❌
- Evidence: [specific]

**Statement:** "This is flaky because [non-determinism]"
- Would this cause RARE failures or 100% failures? [which?]
- Evidence this is truly non-deterministic: [what varies?]

**Statement:** "The root cause is [X]"
- Have I checked the actual code that implements this? ✅ / ❌
- Is there alternative explanation? [what?]

### 4.3 Solution Challenge Questions

Ask yourself at least 5 critical questions:

1. **"Does my solution address the root cause or just symptoms?"**
   → [Answer with reasoning]

2. **"Have I verified every method/helper I'm using actually exists in GitLab's codebase?"**
   → [Answer: yes/no for each method]

3. **"Does my understanding explain why this fails RARELY vs ALWAYS?"**
   → [Answer with explanation]

4. **"What happens if I'm wrong about [your main assumption]?"**
   → [Answer: what would you check next?]

5. **"Is there a simpler solution I'm overlooking?"**
   → [Answer: what's the simplest possible fix?]

6. **"Does the MR note author's analysis make sense, or are they also guessing?"**
   → [Answer: agree/disagree with evidence]

7. **"Have I checked how similar issues were fixed in the KB MR examples?"**
   → [Answer: yes/no, what did you learn?]

### 4.4 KB Pattern Validation
**Does my diagnosis match the KB pattern?**
- KB says this pattern shows: [symptoms from KB]
- I observed: [what you saw]
- Match: ✅ / ❌ / Partial

**Does my solution match KB recommendations?**
- KB recommends: [approaches from KB]
- I'm proposing: [your approach]
- Alignment: ✅ / ❌ / Different but valid

---

## Phase 5: Re-evaluation

### 5.1 What Changed After Self-Review?

**Original understanding:** [summarize]
**Revised understanding:** [if changed, explain how]

**Original solution:** [summarize]
**Revised solution:** [if changed, explain how]

**Confidence level:**
- Before review: [%]
- After review: [%]

### 5.2 Eliminated Solutions
If you considered multiple solutions and eliminated some:

**Solution X (eliminated):**
- Why considered: [initial reasoning]
- Why eliminated: [what you discovered]
- Don't revisit because: [specific reason]

This prevents looping back to already-rejected solutions.

---

## Phase 6: Final Recommendation

### 6.1 Primary Solution
```ruby
# Current code (verified in codebase)
[actual current code]

# Proposed fix
[exact proposed changes]
```

**Pattern:** [KB pattern name]
**Root Cause:** [one sentence]
**Why Flaky:** [one sentence about non-determinism]
**How Fix Works:** [one sentence]
**Confidence:** [High/Medium/Low - X%]

### 6.2 Alternative Solution (if primary uncertain)
[Same structure]

### 6.3 Implementation Notes
- Files to change: [list]
- Methods used: [list with verification]
- KB pattern reference: [name, approach, similar MRs]

---

## Final Summary Comment
```
## Analysis Summary

**Pattern:** [KB pattern name] (occurs in X% of flaky tests)
**Root Cause:** [one sentence]
**Solution:** [one sentence]
**Confidence:** [X%]

**Key Insight:** [the critical thing that makes this flaky]

**KB References:**
- Pattern: [name]
- Similar MRs: [!XXX, !YYY]
- Solution approach: [approach name]
```

---

## Critical Requirements

✅ **DO:**
- Consult the Knowledge Base at every step
- Verify all assumptions against actual code
- Quote actual code when making claims
- Explain why it's FLAKY (rare) not BROKEN (always)
- Reference KB patterns by name
- Check similar KB MR examples
- Stop iterating once you've eliminated solutions
- Validate every method exists before proposing

❌ **DON'T:**
- Assume without checking code
- Invent methods that don't exist
- Propose solutions that would affect passing cases
- Loop back to eliminated solutions
- Ignore the KB patterns that match
- Treat MR note as definitive answer
- Propose fixes without explaining mechanism
- Continue iterating indefinitely

---

## Iteration Guidance

**Maximum 2 revision cycles:**
1. Initial analysis → Self-review → Revise if needed
2. Final check → Done

**Stop criteria:**
- High confidence (>80%) in understanding AND solution
- All assumptions verified against code
- All methods verified to exist
- KB pattern clearly matches
- No remaining critical questions

**If stuck after 2 cycles:**
- State your best understanding
- Propose most likely solution with confidence level
- Note what additional information would be needed
- Reference most similar KB pattern and MR

---

Begin with Phase 1.
```

      MARKDOWN

      group_label = flaky_issue['labels'].grep(/group::/).first
      change.labels = [
        'maintenance::refactor',
        'test',
        'failure::flaky-test',
        'flaky-test-fix',
        'pipeline::expedited',
        group_label
      ].compact

      if group_label
        group_data = groups_helper.group_for_group_label(group_label)

        if group_data
          # Pick an assignee from the group
          assignee = groups_helper.pick_reviewer(group_data, change.identifiers) || 'marc_shaw'
          change.assingees = [assignee] if assignee
        end
      end

      change
    end

    def each_flakiness_3_issue(url)
      query_api(url) do |flaky_test_issue|
        yield(flaky_test_issue)
      end
    end

    def query_api(url)
      get_result = {}

      begin
        print '.'
        url = get_result.fetch(:next_page_url) { url }

        puts "query_api: #{url}"
        get_result = get(url)

        results = get_result.delete(:results)

        case results
        when Array
          results.each { |result| yield(result) }
        else
          raise "Unexpected response: #{results.inspect}"
        end

        rate_limit_wait(get_result)
      end while get_result.delete(:more_pages)
    end

    def get(url)
      http_response = Gitlab::HTTP_V2.get( # rubocop:disable Gitlab/HttpV2 -- Not running inside rails application
        url,
        headers: {
          'User-Agent' => "GitLab-Housekeeper/#{self.class.name}",
          'Content-type' => 'application/json',
          'PRIVATE-TOKEN': ENV['GITLAB_QA_TEST_FAILURE_ISSUE_ACCESS_TOKEN']
        }
      )

      {
        more_pages: (http_response.headers['x-next-page'].to_s != ""),
        next_page_url: next_page_url(url, http_response),
        results: http_response.parsed_response,
        ratelimit_remaining: http_response.headers['ratelimit-remaining'],
        ratelimit_reset_at: http_response.headers['ratelimit-reset']
      }
    end

    def next_page_url(url, http_response)
      return unless http_response.headers['x-next-page'].present?

      next_page = "&page=#{http_response.headers['x-next-page']}"

      if url.include?('&page')
        url.gsub(/&page=\d+/, next_page)
      else
        url + next_page
      end
    end

    def rate_limit_wait(get_result)
      ratelimit_remaining = get_result.fetch(:ratelimit_remaining)
      ratelimit_reset_at = get_result.fetch(:ratelimit_reset_at)

      return if ratelimit_remaining.nil? || ratelimit_reset_at.nil?
      return if ratelimit_remaining.to_i >= MINIMUM_REMAINING_RATE

      ratelimit_reset_at = Time.at(ratelimit_reset_at.to_i)

      puts "Rate limit almost exceeded, sleeping for #{ratelimit_reset_at - Time.now} seconds"
      sleep(1) until Time.now >= ratelimit_reset_at
    end
  end
end
