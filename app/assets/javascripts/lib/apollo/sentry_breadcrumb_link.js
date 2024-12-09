import { ApolloLink } from '@apollo/client/core';
import * as Sentry from '~/sentry/sentry_browser_wrapper';

/**
 * An ApolloLink that sets a breadcrumb to make the GraphQL operation visible
 * in the Sentry report.
 *
 * See: https://develop.sentry.dev/sdk/data-model/event-payloads/breadcrumbs/
 */
export const sentryBreadcrumbLink = new ApolloLink((operation, forward) => {
  Sentry.addBreadcrumb({
    category: 'graphql',
    level: 'info',
    data: {
      operationName: operation.operationName,
    },
  });

  forward(operation);
});
