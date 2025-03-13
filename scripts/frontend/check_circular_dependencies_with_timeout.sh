#!/bin/bash

# in seconds
TIMEOUT_DURATION=30

# Run the circular dependencies check with the provided timeout, passing all provided files
timeout "${TIMEOUT_DURATION}"s yarn run deps:check "$@"
exit_code=$?

if [ $exit_code -eq 124 ]; then
  echo "Circular dependency check timed out!"
else
  echo "Circular dependency check completed with exit code: $exit_code."
  exit $exit_code
fi
