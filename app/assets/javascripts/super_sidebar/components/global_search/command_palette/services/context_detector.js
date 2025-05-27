/**
 * Service to detect the current page context for command palette actions
 */
export class ContextDetector {
  static getMergeRequestContext() {
    try {
      const path = window.location.pathname;
      const match = path.match(/\/([^/]+\/[^/]+)\/-\/merge_requests\/(\d+)/);

      if (match) {
        return {
          type: 'merge_request',
          projectPath: match[1],
          iid: match[2],
          id: this.getMergeRequestId(),
        };
      }
    } catch (error) {
      // eslint-disable-next-line no-console
      console.warn('Failed to parse merge request context:', error);
    }

    return null;
  }

  static getMergeRequestId() {
    try {
      // Try to get MR ID from DOM data attribute
      const mrElement = document.querySelector('[data-merge-request-id]');
      if (mrElement && mrElement.dataset.mergeRequestId) {
        return mrElement.dataset.mergeRequestId;
      }

      // Fallback to extracting from URL
      const match = window.location.pathname.match(/\/merge_requests\/(\d+)/);
      return match ? match[1] : null;
    } catch (error) {
      // eslint-disable-next-line no-console
      console.warn('Failed to get merge request ID:', error);
      return null;
    }
  }

  static getMergeRequestState() {
    try {
      // Try to get MR state from DOM
      const stateElement = document.querySelector('[data-merge-request-state]');
      if (stateElement && stateElement.dataset.mergeRequestState) {
        return stateElement.dataset.mergeRequestState;
      }

      // Fallback to checking page indicators
      if (document.querySelector('.status-box-closed')) return 'closed';
      if (document.querySelector('.status-box-merged')) return 'merged';
      if (document.querySelector('.status-box-open')) return 'opened';

      // Check for draft status
      if (
        document.querySelector(
          '.status-box-draft, [data-testid="merge-request-status-badge"]:contains("Draft")',
        )
      ) {
        return 'draft';
      }
    } catch (error) {
      // eslint-disable-next-line no-console
      console.warn('Failed to get merge request state:', error);
    }

    return 'opened'; // Default assumption
  }

  static canUserPerformAction(action) {
    try {
      // Check if we're on a merge request page first
      const isOnMergeRequestPage = this.isMergeRequestPage();
      if (!isOnMergeRequestPage) {
        return false;
      }

      // Get current MR state
      const mrState = this.getMergeRequestState();

      // Most actions require an open merge request
      if (['approve', 'unapprove', 'rebase'].includes(action) && mrState !== 'opened') {
        return false;
      }

      switch (action) {
        case 'approve':
        case 'unapprove':
          return this.canApprove();

        case 'rebase':
          return this.canRebase();

        case 'close':
        case 'reopen':
        case 'draft':
        case 'ready':
          return this.canUpdate();

        case 'merge':
          return this.canMerge();

        default:
          // For unknown actions, be permissive if we're on a MR page
          return true;
      }
    } catch (error) {
      // eslint-disable-next-line no-console
      console.warn('Failed to check user permissions:', error);
      return false;
    }
  }

  static canApprove() {
    // Check if approve button exists and is not disabled
    const approveButton = document.querySelector(
      '[data-testid="approve-button"], .js-approve-btn, .approve-btn',
    );
    if (approveButton && !approveButton.disabled) {
      return true;
    }

    // Check data attribute as fallback
    const mergeRequestPage = document.querySelector('.merge-request-page');
    if (mergeRequestPage && mergeRequestPage.dataset.canApprove === 'true') {
      return true;
    }

    // If we can see approval-related UI, assume we can approve
    const approvalWidget = document.querySelector('.mr-widget-approvals, .approval-summary');
    return Boolean(approvalWidget);
  }

  static canRebase() {
    // Check for rebase-related buttons or indicators
    const rebaseButton = document.querySelector(
      '[data-testid="rebase-button"], .js-rebase-btn, .rebase-button',
    );
    if (rebaseButton) {
      return !rebaseButton.disabled;
    }

    // Check data attribute
    const mrPage = document.querySelector('.merge-request-page');
    if (mrPage && mrPage.dataset.canUpdate === 'true') {
      // Additional check for push permissions
      const sourceProject = mrPage.dataset.sourceProjectId;
      const targetProject = mrPage.dataset.targetProjectId;

      // If source and target are the same project, likely can rebase
      if (sourceProject && targetProject && sourceProject === targetProject) {
        return true;
      }
    }

    // Check for merge request widget that might show rebase option
    const mrWidget = document.querySelector('.mr-widget-section, .mr-widget-body');
    if (mrWidget && mrWidget.textContent.includes('rebase')) {
      return true;
    }

    return false;
  }

  static canUpdate() {
    // Check for update permissions
    const updatePage = document.querySelector('.merge-request-page');
    if (updatePage && updatePage.dataset.canUpdate === 'true') {
      return true;
    }

    // Fallback: if we can see edit buttons, assume we can update
    const editButton = document.querySelector('[data-testid="edit-button"], .js-issuable-edit');
    return Boolean(editButton);
  }

  static canMerge() {
    // Check data attribute
    const mergePage = document.querySelector('.merge-request-page');
    if (mergePage && mergePage.dataset.canMerge === 'true') {
      return true;
    }

    // Check for merge button
    const mergeButton = document.querySelector('[data-testid="merge-button"], .js-merge-btn');
    return mergeButton && !mergeButton.disabled;
  }

  static isMergeRequestPage() {
    try {
      return Boolean(this.getMergeRequestContext());
    } catch (error) {
      // eslint-disable-next-line no-console
      console.warn('Failed to check if on merge request page:', error);
      return false;
    }
  }

  /**
   * Get additional context information about the current merge request
   * @returns {Object|null} Additional context or null if not available
   */
  static getAdditionalContext() {
    try {
      const context = this.getMergeRequestContext();
      if (!context) return null;

      const mrPage = document.querySelector('.merge-request-page');
      if (!mrPage) return context;

      // Extract additional information from data attributes
      const additionalInfo = {
        ...context,
        canUpdate: mrPage.dataset.canUpdate === 'true',
        canMerge: mrPage.dataset.canMerge === 'true',
        canApprove: mrPage.dataset.canApprove === 'true',
        sourceProjectId: mrPage.dataset.sourceProjectId,
        targetProjectId: mrPage.dataset.targetProjectId,
        sourceBranch: mrPage.dataset.sourceBranch,
        targetBranch: mrPage.dataset.targetBranch,
      };

      return additionalInfo;
    } catch (error) {
      // eslint-disable-next-line no-console
      console.warn('Failed to get additional context:', error);
      return this.getMergeRequestContext();
    }
  }

  /**
   * Check if the current user is the author of the merge request
   * @returns {boolean} True if current user is the author
   */
  static isCurrentUserAuthor() {
    try {
      const authorElement = document.querySelector(
        '[data-testid="merge-request-author"], .js-user-link[data-user-id]',
      );
      if (!authorElement) return false;

      const authorId = authorElement.dataset.userId;
      const currentUserId = window.gon?.current_user_id || window.gjs?.current_user_id;

      return Boolean(
        authorId && currentUserId && parseInt(authorId, 10) === parseInt(currentUserId, 10),
      );
    } catch (error) {
      // eslint-disable-next-line no-console
      console.warn('Failed to check if current user is author:', error);
      return false;
    }
  }

  /**
   * Get current user's role in the project
   * @returns {string|null} User's role or null if not determinable
   */
  static getCurrentUserRole() {
    try {
      // This would need to be implemented based on how GitLab exposes user roles
      // For now, we'll make educated guesses based on available permissions

      if (this.canMerge()) return 'maintainer';
      if (this.canUpdate() || this.canRebase()) return 'developer';
      if (this.canApprove()) return 'reporter';

      return 'guest';
    } catch (error) {
      // eslint-disable-next-line no-console
      console.warn('Failed to determine user role:', error);
      return null;
    }
  }

  /**
   * Check if the merge request has conflicts
   * @returns {boolean} True if there are merge conflicts
   */
  static hasMergeConflicts() {
    try {
      const conflictIndicator = document.querySelector(
        '.mr-widget-body .ci-status-icon-failed, .merge-request-widget-body [data-testid="merge-conflicts-text"]',
      );

      if (conflictIndicator) {
        const text = conflictIndicator.textContent.toLowerCase();
        return text.includes('conflict') || text.includes('cannot be merged');
      }

      return false;
    } catch (error) {
      // eslint-disable-next-line no-console
      console.warn('Failed to check for merge conflicts:', error);
      return false;
    }
  }

  /**
   * Get merge request statistics
   * @returns {Object} Statistics object
   */
  static getMergeRequestStats() {
    try {
      const context = this.getMergeRequestContext();
      if (!context) return null;

      return {
        id: context.id,
        iid: context.iid,
        projectPath: context.projectPath,
        state: this.getMergeRequestState(),
        canApprove: this.canUserPerformAction('approve'),
        canRebase: this.canUserPerformAction('rebase'),
        canMerge: this.canUserPerformAction('merge'),
        canUpdate: this.canUserPerformAction('close'),
        hasConflicts: this.hasMergeConflicts(),
        isAuthor: this.isCurrentUserAuthor(),
        userRole: this.getCurrentUserRole(),
        timestamp: new Date().toISOString(),
      };
    } catch (error) {
      // eslint-disable-next-line no-console
      console.warn('Failed to get merge request stats:', error);
      return null;
    }
  }
}
