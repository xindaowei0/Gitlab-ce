import { isObject } from 'lodash';
import { InMemoryCache } from '@apollo/client/core';
import { createMockClient as createMockApolloClient } from 'mock-apollo-client';
import VueApollo from 'vue-apollo';
import possibleTypes from '~/graphql_shared/possible_types.json';
import { typePolicies } from '~/lib/graphql';

function parseVariableDefinition(varDef) {
  return {
    name: varDef.variable.name.value,
    required: varDef.type.kind === 'NonNullType',
  };
}

/**
 * @param queryDoc - The graphql Document of the query
 */
function getQueryVariables(queryDoc) {
  if (queryDoc?.kind !== 'Document') {
    // eslint-disable-next-line no-console
    console.log(
      '[mock_apollo_helper] Expected Document to parse variables from. Received:',
      queryDoc,
    );
    return null;
  }

  if (queryDoc.definitions.length !== 1) {
    // eslint-disable-next-line no-console
    console.log(
      '[mock_apollo_helper] Expected Document with single definition, received definitions.length:',
      queryDoc.definitions.length,
    );
    return null;
  }

  const [queryDef] = queryDoc.definitions;
  const variables = queryDef.variableDefinitions?.map(parseVariableDefinition);

  return variables;
}

/**
 * Filters the given arguments received at runtime with the given known variables of the query
 *
 * @param {unknown[]} args
 * @param {{ name: string, required: boolean }[]} knownVariables
 * @returns
 */
function filterArguments(args, knownVariables) {
  // If knownVariables is falsey, let's treat that as "unknown" and not make any assumptions...
  if (!knownVariables) {
    return args;
  }

  // We can only transform the first argument.
  if (!args.length) {
    return args;
  }

  const [firstArg, ...restArgs] = args;

  // We can only transform an object of variables.
  if (!isObject(firstArg)) {
    return [firstArg, ...restArgs];
  }

  // TODO: We want to blow up when a required variable is not present.
  const transformedArgEntries = Object.entries(firstArg).filter(([key]) =>
    knownVariables.some((x) => x.name === key),
  );
  const transformedArg = Object.fromEntries(transformedArgEntries);

  return [transformedArg, ...restArgs];
}

export function createMockClient(handlers = [], resolvers = {}, cacheOptions = {}) {
  const cache = new InMemoryCache({
    possibleTypes,
    typePolicies,
    ...cacheOptions,
  });

  const mockClient = createMockApolloClient({ cache, resolvers });

  if (Array.isArray(handlers)) {
    handlers.forEach(([query, value]) => {
      const queryVariables = getQueryVariables(query);

      return mockClient.setRequestHandler(query, (...args) =>
        // note: We filter the given args to *only* include the actual variables that the graphql query expects
        Promise.resolve(value(...filterArguments(args, queryVariables))).then((r) => ({ ...r })),
      );
    });
  } else {
    throw new Error('You should pass an array of handlers to mock Apollo client');
  }

  return mockClient;
}

export default function createMockApollo(handlers, resolvers, cacheOptions) {
  const mockClient = createMockClient(handlers, resolvers, cacheOptions);
  return new VueApollo({ defaultClient: mockClient });
}
