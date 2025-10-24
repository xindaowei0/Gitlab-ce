# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Search::Scopes, feature_category: :global_search do
  # Since tests run in EE environment by default, we need to explicitly check
  # We'll mark CE-specific tests with stub_ee(false) where needed

  describe '.all_scope_names' do
    it 'returns all defined scope names as strings' do
      scope_names = described_class.all_scope_names

      expect(scope_names).to include('projects', 'issues', 'merge_requests', 'blobs', 'users')
      expect(scope_names).to all(be_a(String))
    end
  end

  describe '.available_for_context' do
    context 'for global context' do
      it 'returns scopes available for global search' do
        scopes = described_class.available_for_context(context: :global, search_type: :basic)

        expect(scopes).to include('projects', 'issues', 'merge_requests', 'milestones', 'users')
        expect(scopes).not_to include('blobs') # requires advanced search for global
      end

      it 'includes code scope when search_type is advanced' do
        scopes = described_class.available_for_context(context: :global, search_type: :advanced)

        expect(scopes).to include('blobs', 'commits', 'wiki_blobs', 'notes')
      end

      it 'includes EE scopes in EE environment', if: Gitlab.ee? do
        scopes = described_class.available_for_context(context: :global, search_type: :advanced)

        expect(scopes).to include('epics')
      end
    end

    context 'for project context' do
      it 'returns scopes available for project search' do
        scopes = described_class.available_for_context(context: :project, search_type: :basic)

        expect(scopes).to include('blobs', 'issues', 'merge_requests', 'wiki_blobs', 'commits', 'notes', 'milestones',
          'users')
        expect(scopes).not_to include('projects') # not available in project context
      end

      it 'includes code scope even in basic search for projects' do
        scopes = described_class.available_for_context(context: :project, search_type: :basic)

        expect(scopes).to include('blobs')
      end

      it 'excludes epics in project context' do
        scopes = described_class.available_for_context(context: :project, search_type: :advanced)

        expect(scopes).not_to include('epics')
      end
    end

    context 'for group context' do
      it 'returns scopes available for group search' do
        scopes = described_class.available_for_context(context: :group, search_type: :advanced)

        expect(scopes).to include('projects', 'issues', 'merge_requests', 'blobs')
        expect(scopes).to include('milestones', 'users')
      end

      it 'includes epics in group context on EE', if: Gitlab.ee? do
        scopes = described_class.available_for_context(context: :group, search_type: :advanced)

        expect(scopes).to include('epics')
      end
    end
  end

  describe '.valid_scope?' do
    it 'returns true for valid CE scopes' do
      expect(described_class.valid_scope?('projects')).to be true
      expect(described_class.valid_scope?('issues')).to be true
      expect(described_class.valid_scope?('blobs')).to be true
    end

    it 'returns false for invalid scopes' do
      expect(described_class.valid_scope?('invalid_scope')).to be false
      expect(described_class.valid_scope?('')).to be false
      expect(described_class.valid_scope?(nil)).to be false
    end

    it 'returns true for EE scopes on EE instance', if: Gitlab.ee? do
      expect(described_class.valid_scope?('epics')).to be true
    end

    context 'with context parameter' do
      it 'validates scope is available in given context' do
        expect(described_class.valid_scope?('projects', context: :global)).to be true
        expect(described_class.valid_scope?('projects', context: :project)).to be false
      end

      it 'validates blobs scope for different contexts' do
        expect(described_class.valid_scope?('blobs', context: :project)).to be true
        expect(described_class.valid_scope?('blobs', context: :global)).to be true
      end
    end
  end

  describe '.enabled_scopes' do
    let(:settings) { instance_double(ApplicationSetting) }

    before do
      # Stub CE settings
      allow(settings).to receive_messages(
        global_search_issues_enabled?: true,
        global_search_merge_requests_enabled?: true,
        global_search_snippet_titles_enabled?: true,
        global_search_users_enabled?: true
      )

      # Stub EE settings (if running in EE)
      if Gitlab.ee?
        allow(settings).to receive_messages(global_search_code_enabled?: true, global_search_wiki_enabled?: true,
          global_search_commits_enabled?: true, global_search_epics_enabled?: true)
      end
    end

    context 'for global context' do
      it 'returns only enabled scopes based on settings' do
        allow(settings).to receive_messages(global_search_issues_enabled?: true,
          global_search_merge_requests_enabled?: false, global_search_users_enabled?: true)

        allow(settings).to receive(:global_search_code_enabled?).and_return(false) if Gitlab.ee?

        scopes = described_class.enabled_scopes(context: :global, settings: settings)

        expect(scopes).to include('issues', 'users', 'projects', 'milestones')
        expect(scopes).not_to include('merge_requests')
      end
    end

    context 'for project context' do
      it 'returns all available scopes regardless of global settings' do
        allow(settings).to receive_messages(global_search_issues_enabled?: false,
          global_search_merge_requests_enabled?: false)

        scopes = described_class.enabled_scopes(context: :project, settings: settings)

        expect(scopes).to include('issues', 'merge_requests', 'blobs')
      end
    end
  end

  describe '.scope_enabled_for_global_search?' do
    let(:settings) { instance_double(ApplicationSetting) }

    before do
      allow(settings).to receive_messages(
        global_search_issues_enabled?: true,
        global_search_merge_requests_enabled?: true,
        global_search_snippet_titles_enabled?: true,
        global_search_users_enabled?: true
      )
    end

    it 'returns true for scopes without settings check' do
      expect(described_class.scope_enabled_for_global_search?('projects', settings, :global)).to be true
      expect(described_class.scope_enabled_for_global_search?('milestones', settings, :global)).to be true
    end

    it 'checks application settings for scopes with settings' do
      allow(settings).to receive(:global_search_issues_enabled?).and_return(false)

      expect(described_class.scope_enabled_for_global_search?('issues', settings, :global)).to be false
    end

    it 'returns true for project context regardless of global settings' do
      allow(settings).to receive(:global_search_issues_enabled?).and_return(false)

      expect(described_class.scope_enabled_for_global_search?('issues', settings, :project)).to be true
    end
  end

  describe '.label_for' do
    it 'returns the human-readable label for a scope' do
      expect(described_class.label_for('projects')).to eq('Projects')
      expect(described_class.label_for('blobs')).to eq('Code')
      expect(described_class.label_for('merge_requests')).to eq('Merge requests')
    end

    it 'returns nil for invalid scope' do
      expect(described_class.label_for('invalid')).to be_nil
    end
  end

  describe '.default_scope_options' do
    it 'returns array of hashes with value and text' do
      options = described_class.default_scope_options

      expect(options).to be_an(Array)
      expect(options.first).to have_key(:value)
      expect(options.first).to have_key(:text)
    end

    it 'sorts options by defined sort order' do
      options = described_class.default_scope_options
      values = options.pluck(:value)

      # Projects (sort: 1) should come before Issues (sort: 4)
      expect(values.index('projects')).to be < values.index('issues')
    end

    it 'includes only scopes available on CE' do
      options = described_class.default_scope_options
      values = options.pluck(:value)

      expect(values).to include('projects', 'issues', 'users')
      expect(values).not_to include('epics')
    end
  end

  describe '.validate_default_scope' do
    let(:settings) { instance_double(ApplicationSetting) }

    before do
      allow(settings).to receive_messages(
        global_search_issues_enabled?: true,
        global_search_merge_requests_enabled?: true,
        global_search_snippet_titles_enabled?: true,
        global_search_users_enabled?: true
      )

      if Gitlab.ee?
        allow(settings).to receive_messages(
          global_search_code_enabled?: true,
          global_search_wiki_enabled?: true,
          global_search_commits_enabled?: true,
          global_search_epics_enabled?: true
        )
      end
    end

    it 'returns empty array for valid scope' do
      errors = described_class.validate_default_scope('projects', settings)

      expect(errors).to be_empty
    end

    it 'returns empty array for blank scope' do
      errors = described_class.validate_default_scope('', settings)

      expect(errors).to be_empty
    end

    it 'returns error for invalid scope' do
      errors = described_class.validate_default_scope('invalid_scope', settings)

      expect(errors).to include(match(/is not a valid search scope/))
    end

    it 'returns error when scope is disabled by settings' do
      allow(settings).to receive(:global_search_issues_enabled?).and_return(false)
      errors = described_class.validate_default_scope('issues', settings)

      expect(errors).to include(match(/currently disabled/))
      expect(errors.first).to include('Global search issues enabled')
    end

    it 'validates EE scopes correctly on EE instance', if: Gitlab.ee? do
      allow(settings).to receive(:global_search_epics_enabled?).and_return(false)
      errors = described_class.validate_default_scope('epics', settings)

      expect(errors).not_to be_empty
      expect(errors).to include(match(/currently disabled/))
    end
  end
end
