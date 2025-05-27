import { gql } from '@apollo/client/core';

const MERGE_REQUEST_QUICK_ACTION = gql`
  mutation MergeRequestQuickAction($projectPath: ID!, $iid: String!, $action: String!) {
    mergeRequestQuickAction(input: { projectPath: $projectPath, iid: $iid, action: $action }) {
      mergeRequest {
        id
        state
        draft
        title
      }
      errors
    }
  }
`;

/**
 * Service to execute quick actions on merge requests
 */
export class QuickActionExecutor {
  constructor(apollo) {
    this.apollo = apollo;
  }

  async execute(context, action) {
    // Validate inputs
    if (!context || !context.projectPath || !context.iid) {
      throw new Error('Invalid merge request context provided');
    }

    if (!action || typeof action !== 'string') {
      throw new Error('Invalid action specified');
    }

    // Validate action is allowed
    const allowedActions = ['approve', 'unapprove', 'rebase'];
    if (!allowedActions.includes(action)) {
      throw new Error(`Action '${action}' is not supported`);
    }

    const startTime = performance.now();

    try {
      // eslint-disable-next-line no-console
      console.log('Executing action:', { context, action });

      // Check if Apollo client is available
      if (!this.apollo || !this.apollo.mutate) {
        throw new Error('Apollo client not properly configured');
      }

      const result = await this.apollo.mutate({
        mutation: MERGE_REQUEST_QUICK_ACTION,
        variables: {
          projectPath: context.projectPath,
          iid: context.iid,
          action: action,
        },
        // Add error handling options
        errorPolicy: 'all',
        fetchPolicy: 'no-cache', // Ensure fresh data
      });

      // eslint-disable-next-line no-console
      console.log('GraphQL mutation result:', result);

      // Handle GraphQL errors
      if (result.errors && result.errors.length > 0) {
        const errorMessage = result.errors.map((error) => error.message).join(', ');
        throw new Error(`GraphQL errors: ${errorMessage}`);
      }

      // Handle mutation-specific errors
      if (result.data?.mergeRequestQuickAction?.errors?.length > 0) {
        throw new Error(result.data.mergeRequestQuickAction.errors[0]);
      }

      // Ensure we have a valid result
      if (!result.data?.mergeRequestQuickAction) {
        throw new Error('No data returned from mutation');
      }

      const mergeRequest = result.data.mergeRequestQuickAction.mergeRequest;

      // Validate merge request data
      if (!mergeRequest || !mergeRequest.id) {
        throw new Error('Invalid merge request data returned');
      }

      const duration = performance.now() - startTime;
      // eslint-disable-next-line no-console
      console.log(`Action '${action}' completed successfully in ${duration.toFixed(2)}ms`);

      return {
        success: true,
        action: action,
        mergeRequest: mergeRequest,
        duration: duration,
      };
    } catch (error) {
      const duration = performance.now() - startTime;

      // eslint-disable-next-line no-console
      console.error('Failed to execute merge request action:', {
        action,
        context,
        error: error.message,
        duration: duration.toFixed(2),
      });

      // Enhance error messages for better user experience
      let enhancedError = error;

      if (error.message.includes('Network error')) {
        enhancedError = new Error(
          'Network connection failed. Please check your internet connection and try again.',
        );
      } else if (error.message.includes('permission')) {
        enhancedError = new Error('You do not have permission to perform this action.');
      } else if (error.message.includes('not found')) {
        enhancedError = new Error('Merge request not found or has been deleted.');
      } else if (error.message.includes('GraphQL')) {
        // Keep original GraphQL error but make it more user-friendly
        enhancedError = new Error(`Server error: ${error.message}`);
      }

      // Re-throw with enhanced error for component to handle
      throw enhancedError;
    }
  }

  /**
   * Batch execute multiple actions (for future use)
   * @param {Object} context - The merge request context
   * @param {Array} actions - Array of actions to execute
   * @returns {Promise<Array>} Array of results
   */
  async executeBatch(context, actions) {
    if (!Array.isArray(actions) || actions.length === 0) {
      throw new Error('Actions must be a non-empty array');
    }

    // Execute actions sequentially to avoid race conditions
    const results = [];
    for (const action of actions) {
      try {
        // eslint-disable-next-line no-await-in-loop
        const result = await this.execute(context, action);
        results.push(result);
      } catch (error) {
        results.push({
          success: false,
          action: action,
          error: error.message,
        });
      }
    }

    return results;
  }

  /**
   * Check if an action can be executed without actually executing it
   * @param {Object} context - The merge request context
   * @param {string} action - The action to check
   * @returns {Promise<boolean>} Whether the action can be executed
   */
  // eslint-disable-next-line class-methods-use-this
  async canExecute(context, action) {
    try {
      // This would ideally call a separate GraphQL query to check permissions
      // For now, we'll do basic validation
      if (!context || !context.projectPath || !context.iid) {
        return false;
      }

      const allowedActions = ['approve', 'unapprove', 'rebase'];
      return allowedActions.includes(action);
    } catch (error) {
      // eslint-disable-next-line no-console
      console.warn('Permission check failed:', error);
      return false;
    }
  }

  /**
   * Get the status of the executor
   * @returns {Object} Status information
   */
  getStatus() {
    return {
      isReady: Boolean(this.apollo && this.apollo.mutate),
      apolloClient: Boolean(this.apollo),
      timestamp: new Date().toISOString(),
    };
  }
}
