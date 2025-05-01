import { ApolloLink } from '@apollo/client/core';
import { visit, Kind } from 'graphql';

// Fragment naming convention for new features
const NEW_FRAGMENT_PATTERNS = [
  /New$/, // SomeFragmentNew
  /V\d+_\d+$/, // SomeFragmentV18_1
];

// Variable naming convention for new features
const NEW_VARIABLE_PATTERNS = [
  /New$/i, // includeArchiveNew, limitNew
  /V\d+_\d+$/i, // limitV18_1, filterV18_2
];

// Create Apollo Link that filters out new fragments for ALL operation types
export function createFragmentFilterLink(isNewBackendAvailable) {
  return new ApolloLink((operation, forward) => {
    // If new backend is available, don't modify anything
    if (isNewBackendAvailable) {
      return forward(operation);
    }

    // Get the current operation document
    const document = operation.query;

    // First: identify all fragment names to remove
    const fragmentsToRemove = new Set();

    visit(document, {
      [Kind.FRAGMENT_DEFINITION]: (node) => {
        const fragmentName = node.name.value;
        if (NEW_FRAGMENT_PATTERNS.some((pattern) => pattern.test(fragmentName))) {
          fragmentsToRemove.add(fragmentName);
        }
      },
    });

    // Log the fragments that will be removed for debugging
    if (fragmentsToRemove.size > 0) {
      console.log(
        `Fragment filter: removing ${fragmentsToRemove.size} fragments:`,
        Array.from(fragmentsToRemove).join(', '),
      );
    }

    // Second: identify all variables to remove (both from patterns and from variables object)
    const variablesToRemove = new Set();

    // Check variables in operation
    if (operation.variables) {
      Object.keys(operation.variables).forEach((varName) => {
        if (NEW_VARIABLE_PATTERNS.some((pattern) => pattern.test(varName))) {
          variablesToRemove.add(varName);
        }
      });
    }

    // Also check variable definitions in the document
    visit(document, {
      [Kind.VARIABLE_DEFINITION]: (node) => {
        const variableName = node.variable.name.value;
        if (NEW_VARIABLE_PATTERNS.some((pattern) => pattern.test(variableName))) {
          variablesToRemove.add(variableName);
        }
      },
    });

    // Log the variables that will be removed
    if (variablesToRemove.size > 0) {
      console.log(
        `Fragment filter: removing ${variablesToRemove.size} variables:`,
        Array.from(variablesToRemove).join(', '),
      );
    }

    // Third: process the document to remove everything needed
    const filteredDocument = visit(document, {
      // Remove fragment spreads that reference fragments we're removing
      [Kind.FRAGMENT_SPREAD]: (node) => {
        const fragmentName = node.name.value;
        if (fragmentsToRemove.has(fragmentName)) {
          return null; // Remove this fragment spread
        }
      },

      // Remove fragment definitions of fragments we're removing
      [Kind.FRAGMENT_DEFINITION]: (node) => {
        const fragmentName = node.name.value;
        if (fragmentsToRemove.has(fragmentName)) {
          return null; // Remove this fragment definition
        }
      },

      // Remove variable definitions of variables we're removing
      [Kind.VARIABLE_DEFINITION]: (node) => {
        const variableName = node.variable.name.value;
        if (variablesToRemove.has(variableName)) {
          return null; // Remove this variable definition
        }
      },

      // Handle fields with arguments
      [Kind.FIELD]: (node) => {
        // If there are no arguments, keep the field unchanged
        if (!node.arguments || node.arguments.length === 0) {
          return undefined; // Return undefined to keep the node as is
        }

        // Check if any argument uses a variable we need to remove
        let hasRemovedArgs = false;
        const filteredArgs = node.arguments.filter((arg) => {
          // Only check arguments with variable values
          if (arg.value.kind === Kind.VARIABLE) {
            const varName = arg.value.name.value;

            // If this argument uses a variable we're removing
            if (variablesToRemove.has(varName)) {
              hasRemovedArgs = true;
              return false; // Filter out this argument
            }
          }

          // Also check if the argument name itself matches our patterns
          // (this is a secondary check, probably less common)
          if (NEW_VARIABLE_PATTERNS.some((pattern) => pattern.test(arg.name.value))) {
            hasRemovedArgs = true;
            return false; // Filter out this argument
          }

          return true; // Keep all other arguments
        });

        // If we've removed any arguments, return a new field node with filtered arguments
        if (hasRemovedArgs) {
          return {
            ...node,
            arguments: filteredArgs,
          };
        }

        // Otherwise, keep the field as is
        return undefined;
      },
    });

    // Replace the operation query with the filtered version
    operation.query = filteredDocument;

    // Filter out the variables from the variables object
    if (operation.variables) {
      const filteredVariables = { ...operation.variables };

      variablesToRemove.forEach((varName) => {
        delete filteredVariables[varName];
      });

      operation.variables = filteredVariables;
    }

    return forward(operation);
  });
}
