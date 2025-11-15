#!/bin/bash
# Script to merge RSpec and E2E backend coverage using lcov
#
# This script:
# 1. Converts Coverband E2E coverage to LCOV format
# 2. Merges RSpec SimpleCov coverage with E2E Coverband coverage
# 3. Produces a combined backend coverage report

set -e

echo "====== Merging Backend Coverage ======"

# Check if lcov is installed
if ! command -v lcov &> /dev/null; then
  echo "Installing lcov..."
  apt-get update && apt-get install -y lcov
fi

# Step 1: Convert Coverband E2E coverage to LCOV
echo "Step 1: Converting E2E Coverband coverage to LCOV..."
ruby scripts/coverage/merge_e2e_backend_coverage.rb

# Step 2: Check if E2E coverage was generated
if [ ! -f "coverage-e2e-backend/coverage.lcov" ]; then
  echo "No E2E backend coverage found. Using RSpec coverage only."

  # Just copy RSpec coverage as the final output
  mkdir -p coverage-backend
  if [ -f "coverage/lcov/gitlab.lcov" ]; then
    cp coverage/lcov/gitlab.lcov coverage-backend/coverage.lcov
    echo "✓ Using RSpec coverage only"
    lcov --summary coverage-backend/coverage.lcov || true
  else
    echo "ERROR: No RSpec coverage found at coverage/lcov/gitlab.lcov"
    exit 1
  fi
else
  # Step 3: Merge RSpec + E2E coverage
  echo "Step 2: Merging RSpec + E2E Coverband coverage..."
  mkdir -p coverage-backend

  lcov \
    --add-tracefile coverage/lcov/gitlab.lcov \
    --add-tracefile coverage-e2e-backend/coverage.lcov \
    --output-file coverage-backend/coverage.lcov \
    --rc lcov_branch_coverage=1

  echo "✓ Backend coverage merged successfully"
  echo ""
  echo "Coverage summary:"
  lcov --summary coverage-backend/coverage.lcov || true
fi

echo ""
echo "====== Backend Coverage Merge Complete ======"
echo "Output: coverage-backend/coverage.lcov"
