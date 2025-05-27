<script>
import { debounce } from 'lodash';
import fuzzaldrinPlus from 'fuzzaldrin-plus';
import { GlDisclosureDropdownGroup, GlLoadingIcon } from '@gitlab/ui';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import axios from '~/lib/utils/axios_utils';
import { DEFAULT_DEBOUNCE_AND_THROTTLE_MS } from '~/lib/utils/constants';
import Tracking, { InternalEvents } from '~/tracking';
import { logError } from '~/lib/logger';
import { __ } from '~/locale';
import { getFormattedItem } from '../utils';
import { ContextDetector } from './services/context_detector';
import { QuickActionExecutor } from './services/quick_action_executor';
import { createAlert } from '~/alert';

import { EVENT_CLICK_PROJECT_SETTING_IN_COMMAND_PALETTE } from '../tracking_constants';
import {
  COMMON_HANDLES,
  COMMAND_HANDLE,
  USER_HANDLE,
  PROJECT_HANDLE,
  ISSUE_HANDLE,
  PATH_HANDLE,
  PAGES_GROUP_TITLE,
  SETTINGS_GROUP_TITLE,
  PATH_GROUP_TITLE,
  GROUP_TITLES,
  MAX_ROWS,
  TRACKING_ACTIVATE_COMMAND_PALETTE,
  TRACKING_HANDLE_LABEL_MAP,
} from './constants';
import SearchItem from './search_item.vue';
import { commandMapper, linksReducer, autocompleteQuery, fileMapper } from './utils';

const trackingMixin = InternalEvents.mixin();

export default {
  name: 'CommandPaletteItems',
  components: {
    GlDisclosureDropdownGroup,
    GlLoadingIcon,
    SearchItem,
  },
  mixins: [Tracking.mixin(), trackingMixin],
  inject: [
    'commandPaletteCommands',
    'commandPaletteLinks',
    'autocompletePath',
    'settingsPath',
    'searchContext',
    'projectFilesPath',
    'projectBlobPath',
  ],
  props: {
    searchQuery: {
      type: String,
      required: true,
    },
    handle: {
      type: String,
      required: true,
      validator: (value) => {
        return [...COMMON_HANDLES, PATH_HANDLE].includes(value);
      },
    },
  },
  data: () => ({
    groups: [],
    loading: false,
    projectFiles: [],
    userHasApproved: false, // Track approval status
    isExecutingAction: false, // Prevent multiple simultaneous executions
    approvalCheckInterval: null, // For periodic approval status checks
    debouncedSearch: debounce(function debouncedSearch() {
      switch (this.handle) {
        case COMMAND_HANDLE:
          this.getCommandsAndPages();
          break;
        case USER_HANDLE:
        case PROJECT_HANDLE:
        case ISSUE_HANDLE:
          this.getScopedItems();
          break;
        case PATH_HANDLE:
          this.getProjectFiles();
          break;
        default:
          break;
      }
    }, DEFAULT_DEBOUNCE_AND_THROTTLE_MS),
    settings: [],
  }),
  computed: {
    isCommandMode() {
      return this.handle === COMMAND_HANDLE;
    },
    isPathMode() {
      return this.handle === PATH_HANDLE;
    },
    commands() {
      return this.commandPaletteCommands.map(commandMapper);
    },
    links() {
      return this.commandPaletteLinks.reduce(linksReducer, []);
    },
    filteredCommands() {
      return this.searchQuery
        ? this.commands
            .map(({ name, items }) => {
              return {
                name,
                items: this.filterBySearchQuery(items, 'text'),
              };
            })
            .filter(({ items }) => items.length)
        : this.commands;
    },
    hasResults() {
      return this.groups?.length && this.groups.some((group) => group.items?.length);
    },
    hasSearchQuery() {
      if (this.isCommandMode || this.isPathMode) {
        return this.searchQuery?.length > 0;
      }
      return this.searchQuery?.length > 2;
    },
    searchTerm() {
      if (this.handle === ISSUE_HANDLE) {
        return `${ISSUE_HANDLE}${this.searchQuery}`;
      }
      return this.searchQuery;
    },
    filteredProjectFiles() {
      if (!this.searchQuery) {
        return this.projectFiles.slice(0, MAX_ROWS);
      }
      return this.filterBySearchQuery(this.projectFiles, 'text').slice(0, MAX_ROWS);
    },
    // Merge request context detection
    mergeRequestContext() {
      return ContextDetector.getMergeRequestContext();
    },
    isMergeRequestContext() {
      return !!this.mergeRequestContext;
    },
    mergeRequestState() {
      return ContextDetector.getMergeRequestState();
    },
    // Enhanced merge request stats
    mergeRequestStats() {
      return ContextDetector.getMergeRequestStats();
    },
    // Merge request actions with approve/unapprove logic
    mergeRequestActions() {
      if (!this.isMergeRequestContext) return [];

      const actions = [];

      // Add rebase action
      if (this.canRebaseMergeRequest) {
        actions.push({
          text: 'Rebase source branch',
          href: '#',
          action: 'rebase',
          available: true,
        });
      }

      // Add approve or unapprove based on current user's approval status
      if (this.canApproveMergeRequest) {
        if (this.userHasApproved) {
          actions.push({
            text: 'Unapprove merge request',
            href: '#',
            action: 'unapprove',
            available: true,
          });
        } else {
          actions.push({
            text: 'Approve merge request',
            href: '#',
            action: 'approve',
            available: true,
          });
        }
      }

      return actions.filter((action) => action.available);
    },
    // Permission checks
    canRebaseMergeRequest() {
      return (
        this.mergeRequestState === 'opened' &&
        ContextDetector.canUserPerformAction('rebase') &&
        !ContextDetector.hasMergeConflicts()
      );
    },
    canApproveMergeRequest() {
      return this.mergeRequestState === 'opened' && ContextDetector.canUserPerformAction('approve');
    },
  },
  watch: {
    searchQuery: {
      handler() {
        this.debouncedSearch();
      },
      immediate: true,
    },
    handle: {
      handler(value, oldValue) {
        // Do not run search immediately on component creation
        if (oldValue !== undefined) this.debouncedSearch();

        // Track immediately on component creation
        const label = TRACKING_HANDLE_LABEL_MAP[value] ?? 'unknown';
        this.track(TRACKING_ACTIVATE_COMMAND_PALETTE, { label });

        // Fetch settings results only for ">"
        if (value === COMMAND_HANDLE) this.fetchSettings();
      },
      immediate: true,
    },
    // Watch for changes in userHasApproved to refresh the command list
    userHasApproved: {
      handler() {
        // Refresh the command list when approval status changes
        if (this.isCommandMode) {
          this.getCommandsAndPages();
        }
      },
    },
    // Watch merge request context changes
    isMergeRequestContext: {
      handler(isContext) {
        if (isContext) {
          this.setupMergeRequestMonitoring();
        } else {
          this.cleanupMergeRequestMonitoring();
        }
      },
      immediate: true,
    },
  },
  updated() {
    this.$emit('updated');
  },
  mounted() {
    // Check approval status when component mounts
    if (this.isMergeRequestContext) {
      this.checkApprovalStatus();
      this.setupMergeRequestMonitoring();
    }
  },
  beforeDestroy() {
    this.cleanupMergeRequestMonitoring();
  },
  methods: {
    setupMergeRequestMonitoring() {
      // Set up periodic approval status checks
      if (this.approvalCheckInterval) {
        clearInterval(this.approvalCheckInterval);
      }

      // Check approval status every 30 seconds when on MR page
      this.approvalCheckInterval = setInterval(() => {
        this.checkApprovalStatus();
      }, 30000);
    },

    cleanupMergeRequestMonitoring() {
      if (this.approvalCheckInterval) {
        clearInterval(this.approvalCheckInterval);
        this.approvalCheckInterval = null;
      }
    },

    checkApprovalStatus() {
      try {
        // Method 1: Look for "Approved by you" text
        const approvedByYou = document.querySelector(
          '[title*="Approved by you"], [aria-label*="Approved by you"]',
        );
        if (approvedByYou || document.body.textContent.includes('Approved by you')) {
          this.userHasApproved = true;
          return;
        }

        // Method 2: Look for approval widget with user's approval
        const approvalItems = document.querySelectorAll(
          '.mr-widget-approvals .approval-item, .approvals-list .approval-item',
        );
        const currentUser = window.gon?.current_user_id || window.gjs?.current_user_id;

        if (currentUser && approvalItems.length > 0) {
          for (const item of approvalItems) {
            const userId = item.dataset.userId || item.getAttribute('data-user-id');
            if (userId && parseInt(userId, 10) === parseInt(currentUser, 10)) {
              this.userHasApproved = true;
              return;
            }
          }
        }

        // Method 3: Check if approve button is NOT blue (meaning we're approved)
        const approveButton = document.querySelector(
          '[data-testid="approve-button"], .js-approve-btn, .approve-btn',
        );
        if (approveButton) {
          const buttonText = approveButton.textContent.toLowerCase();
          const isBlueButton =
            approveButton.classList.contains('btn-confirm') ||
            approveButton.classList.contains('gl-button--confirm');

          // If button is NOT blue, it means we're approved (it would be the unapprove button)
          if (
            !isBlueButton &&
            (buttonText.includes('approved') || buttonText.includes('unapprove'))
          ) {
            this.userHasApproved = true;
            return;
          }

          // If button IS blue and says "Approve", user hasn't approved
          if (isBlueButton && buttonText.includes('approve') && !buttonText.includes('unapprove')) {
            this.userHasApproved = false;
            return;
          }
        }

        // Method 4: Check reviewer section for checkmarks
        const reviewerSection = document.querySelector('.reviewer, [data-testid="reviewer"]');
        if (reviewerSection) {
          const currentUserInReviewer =
            reviewerSection.textContent.toLowerCase().includes('you') ||
            reviewerSection.querySelector('[title*="you" i]');
          const hasCheckmark = reviewerSection.querySelector(
            '.gl-icon[data-testid="check-icon"], .fa-check',
          );

          if (currentUserInReviewer && hasCheckmark) {
            this.userHasApproved = true;
            return;
          }
        }

        this.userHasApproved = false;
      } catch (error) {
        console.warn('Failed to check approval status:', error);
        this.userHasApproved = false;
      }
    },

    // Enhanced approval status refresh with better error handling
    async refreshApprovalSections() {
      try {
        // Get the current page URL
        const currentUrl = window.location.href;

        // Fetch the updated page content
        const response = await fetch(currentUrl, {
          headers: {
            Accept: 'text/html',
            'X-Requested-With': 'XMLHttpRequest',
          },
          credentials: 'same-origin', // Ensure cookies are sent
        });

        if (!response.ok) {
          throw new Error(`HTTP ${response.status}: ${response.statusText}`);
        }

        const html = await response.text();
        const parser = new DOMParser();
        const doc = parser.parseFromString(html, 'text/html');

        // List of sections to update
        const sectionsToUpdate = [
          { selector: '.mr-widget-approvals', name: 'approval widget' },
          { selector: '.reviewer, [data-testid="reviewer"]', name: 'reviewer section' },
          { selector: '.approval-summary', name: 'approval summary' },
          { selector: '.mr-widget-approval-container', name: 'approval container' },
          { selector: '[data-testid="approvals-widget"]', name: 'approvals widget' },
        ];

        let updatedSections = 0;

        sectionsToUpdate.forEach(({ selector, name }) => {
          const currentSection = document.querySelector(selector);
          const newSection = doc.querySelector(selector);

          if (currentSection && newSection) {
            currentSection.innerHTML = newSection.innerHTML;
            updatedSections++;
            console.log(`Updated ${name}`);
          }
        });

        console.log(`Successfully updated ${updatedSections} approval sections`);
      } catch (error) {
        console.error('Failed to refresh approval sections:', error);
        // Fall back to basic approval check
        this.checkApprovalStatus();
      }
    },

    // Debounced approval status refresh to prevent excessive calls
    refreshApprovalStatusAfterDelay: debounce(async function () {
      try {
        await this.refreshApprovalSections();
        // Re-check approval status after refresh
        this.checkApprovalStatus();
      } catch (error) {
        console.error('Failed to refresh approval status:', error);
      }
    }, 1500),

    fetchSettings() {
      let settingsUrl = null;
      const projectId = this.searchContext.project?.id;
      const groupId = this.searchContext.group?.id;

      if (projectId) {
        settingsUrl = `${this.settingsPath}?project_id=${projectId}`;
      } else if (groupId) {
        settingsUrl = `${this.settingsPath}?group_id=${groupId}`;
      } else {
        this.settings = [];
        return;
      }

      axios
        .get(settingsUrl)
        .then((response) => {
          this.settings = response.data;
        })
        .catch((e) => {
          logError(e);
          this.settings = [];
        });
    },

    filterBySearchQuery(items, key = 'keywords') {
      return fuzzaldrinPlus.filter(items, this.searchQuery, { key });
    },

    async getProjectFiles() {
      if (this.projectFilesPath && !this.projectFiles.length) {
        this.loading = true;

        try {
          const response = await axios.get(this.projectFilesPath);
          this.projectFiles = response?.data.map(fileMapper.bind(null, this.projectBlobPath));
        } catch (error) {
          Sentry.captureException(error);
        } finally {
          this.loading = false;
        }
      }

      this.groups = [
        {
          name: PATH_GROUP_TITLE,
          items: this.filteredProjectFiles,
        },
      ];
    },

    getCommandsAndPages() {
      if (!this.searchQuery) {
        this.groups = [...this.commands];

        // Add merge request actions if on MR page
        if (this.isMergeRequestContext && this.mergeRequestActions.length) {
          this.groups.unshift({
            name: 'Quick actions in this merge request',
            items: this.mergeRequestActions,
          });
        }
        return;
      }

      this.groups = [...this.filteredCommands];

      // Add filtered merge request actions
      if (this.isMergeRequestContext) {
        const filteredMRActions = this.filterBySearchQuery(this.mergeRequestActions, 'text');
        if (filteredMRActions.length) {
          this.groups.unshift({
            name: 'Quick actions in this merge request',
            items: filteredMRActions,
          });
        }
      }

      const matchedLinks = this.filterBySearchQuery(this.links);

      if (matchedLinks.length) {
        this.groups.push({
          name: PAGES_GROUP_TITLE,
          items: matchedLinks,
        });
      }

      const matchedSettings = this.filterBySearchQuery(this.settings, 'text');

      if (matchedSettings.length) {
        this.groups.push({
          name: SETTINGS_GROUP_TITLE,
          items: matchedSettings,
        });
      }
    },

    async getScopedItems() {
      if (this.searchQuery?.length < 3) return;

      this.loading = true;

      try {
        const response = await axios.get(
          autocompleteQuery({
            path: this.autocompletePath,
            searchTerm: this.searchTerm,
            handle: this.handle,
            projectId: this.searchContext.project?.id,
          }),
        );

        this.groups = [
          {
            name: GROUP_TITLES[this.handle],
            items: response.data.map(getFormattedItem),
          },
        ];
      } catch (error) {
        Sentry.captureException(error);
      } finally {
        this.loading = false;
      }
    },

    trackingCommands({ text: command }) {
      if (!this.isCommandMode || !this.searchContext.project?.id) {
        return;
      }
      const isSettings = this.settings.some((setting) => setting.text === command);
      if (!isSettings) {
        return;
      }

      this.trackEvent(EVENT_CLICK_PROJECT_SETTING_IN_COMMAND_PALETTE, {
        label: command,
      });
    },

    showToast(message, variant = 'success') {
      // Use GitLab's createAlert for consistent styling
      if (typeof createAlert === 'function') {
        createAlert({
          message,
          variant: variant === 'success' ? 'info' : 'danger',
        });
      } else {
        // Fallback toast implementation
        const toastEl = document.createElement('div');
        toastEl.className = `gl-toast gl-toast--${variant}`;
        const backgroundColor = variant === 'success' ? '#4caf50' : '#f44336';
        toastEl.style.cssText = `
          position: fixed;
          top: 20px;
          right: 20px;
          background: ${backgroundColor};
          color: white;
          padding: 12px 20px;
          border-radius: 4px;
          z-index: 10000;
          box-shadow: 0 2px 8px rgba(0,0,0,0.2);
        `;
        toastEl.textContent = message;
        document.body.appendChild(toastEl);

        setTimeout(() => {
          if (toastEl.parentNode) {
            toastEl.parentNode.removeChild(toastEl);
          }
        }, 3000);
      }
    },

    async executeMergeRequestAction(actionType) {
      // Prevent multiple simultaneous executions
      if (this.isExecutingAction) {
        console.warn('Action already in progress, ignoring duplicate request');
        return;
      }

      this.isExecutingAction = true;
      const startTime = performance.now();

      try {
        // Validate action type
        const allowedActions = ['approve', 'unapprove', 'rebase'];
        if (!allowedActions.includes(actionType)) {
          throw new Error(`Invalid action type: ${actionType}`);
        }

        // Validate context
        const context = this.mergeRequestContext;
        if (!context || !context.projectPath || !context.iid) {
          throw new Error('Invalid merge request context');
        }

        console.log(`Starting ${actionType} action for MR ${context.iid}`);

        const executor = new QuickActionExecutor(this.$apollo);

        // Check if executor is ready
        const status = executor.getStatus?.() || { isReady: true };
        if (!status.isReady) {
          throw new Error('Quick action executor is not ready');
        }

        const result = await executor.execute(context, actionType);

        const duration = performance.now() - startTime;
        console.log(`Action ${actionType} completed successfully in ${duration.toFixed(2)}ms`);

        // Update approval status immediately for approve/unapprove actions
        if (actionType === 'approve') {
          this.userHasApproved = true;
        } else if (actionType === 'unapprove') {
          this.userHasApproved = false;
        }

        // Refresh UI sections after a delay to allow backend processing
        if (['approve', 'unapprove'].includes(actionType)) {
          this.refreshApprovalStatusAfterDelay();
        }

        // Show success message
        let successMessage = '';
        if (actionType === 'rebase') {
          successMessage = __('Merge request rebase started successfully');
        } else if (actionType === 'approve') {
          successMessage = __('Merge request approved successfully');
        } else if (actionType === 'unapprove') {
          successMessage = __('Merge request unapproved successfully');
        } else {
          successMessage = __('Merge request %{action} completed successfully').replace(
            '%{action}',
            actionType,
          );
        }

        this.showToast(successMessage, 'success');

        // Track the action
        this.trackEvent('merge_request_quick_action_executed', {
          action: actionType,
          duration: Math.round(duration),
          success: true,
        });
      } catch (error) {
        const duration = performance.now() - startTime;
        console.error('Failed to execute merge request action:', {
          action: actionType,
          error: error.message,
          duration: duration.toFixed(2),
        });

        // Show error message - use more user-friendly error text
        let errorMessage = __('Failed to %{action} merge request').replace('%{action}', actionType);

        // Use the enhanced error message from executor if available
        if (error.message && !error.message.includes('GraphQL')) {
          errorMessage = error.message;
        }

        this.showToast(errorMessage, 'danger');

        // Track the error
        this.trackEvent('merge_request_quick_action_failed', {
          action: actionType,
          error: error.message,
          duration: Math.round(duration),
        });

        // Re-check approval status in case it changed
        if (['approve', 'unapprove'].includes(actionType)) {
          setTimeout(() => {
            this.checkApprovalStatus();
          }, 2000);
        }
      } finally {
        this.isExecutingAction = false;
      }
    },

    handleActionSelection(item) {
      // Handle merge request actions
      if (item.action && this.isMergeRequestContext) {
        this.executeMergeRequestAction(item.action);

        // Close modal - try to find parent component and call its close method
        this.closeCommandPalette();
        return;
      }

      // Handle existing functionality (settings tracking)
      this.trackingCommands(item);

      // Close modal for other actions too
      this.closeCommandPalette();
    },

    closeCommandPalette() {
      // Try multiple methods to close the command palette
      try {
        // Method 1: Emit close event
        this.$emit('close-palette');

        // Method 2: Find parent modal and close it
        let parent = this.$parent;
        while (parent) {
          if (parent.close && typeof parent.close === 'function') {
            parent.close();
            break;
          }
          if (parent.handleClose && typeof parent.handleClose === 'function') {
            parent.handleClose();
            break;
          }
          if (parent.$refs && parent.$refs.modal && parent.$refs.modal.hide) {
            parent.$refs.modal.hide();
            break;
          }
          parent = parent.$parent;
        }

        // Method 3: Close via DOM if other methods fail
        setTimeout(() => {
          const modal = document.querySelector('.global-search-modal');
          if (modal) {
            const closeButton = modal.querySelector('[data-dismiss="modal"], .btn-close');
            if (closeButton) {
              closeButton.click();
            }
          }
        }, 100);
      } catch (error) {
        console.warn('Failed to close command palette:', error);
      }
    },
  },
};
</script>

<template>
  <div>
    <gl-loading-icon v-if="loading" size="lg" class="gl-my-5" />

    <ul v-else-if="hasResults" class="gl-m-0 gl-list-none gl-p-0">
      <gl-disclosure-dropdown-group
        v-for="(group, index) in groups"
        :key="index"
        :group="group"
        bordered
        :class="{ '!gl-mt-0': index === 0 }"
        @action="handleActionSelection"
      >
        <template #list-item="{ item }">
          <search-item :item="item" :search-query="searchQuery" />
        </template>
      </gl-disclosure-dropdown-group>
    </ul>

    <div v-else-if="hasSearchQuery && !hasResults" class="gl-pl-5 gl-pt-3 gl-text-default">
      {{ __('No results found') }}
    </div>
  </div>
</template>
