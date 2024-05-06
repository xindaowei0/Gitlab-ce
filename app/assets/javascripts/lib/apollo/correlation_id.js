import { ApolloLink } from '@apollo/client/core';
import { memoize } from 'lodash';

/**
 * Returns the ApolloLink used to get the correlation_id from the X-Request-Id response header.
 *
 * The correlationId is added to the response so our components can read and use it:
 * result({ data, correlationId }) { ... }
 */
export const getCorrelationIdLink = memoize(() => {
  return new ApolloLink((operation, forward) => {
    return forward(operation).map((response) => {
      const context = operation.getContext();
      const {
        response: { headers },
      } = context;

      const correlationId = headers?.get('X-Request-Id');

      return {
        correlationId,
        ...response,
      };
    });
  });
});
