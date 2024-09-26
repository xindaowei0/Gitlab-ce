#!/usr/bin/env bash
set -euo pipefail

# These variables are defined in the project's CI/CD variables
HOUSEKEEPER_GITLAB_API_TOKEN=${HOUSEKEEPER_GITLAB_API_TOKEN:?is missing}
HOUSEKEEPER_TARGET_PROJECT_ID=${HOUSEKEEPER_TARGET_PROJECT_ID:?is missing}

# Use the origin remote but with `HOUSEKEEPER_GITLAB_API_TOKEN`
origin_remote=$(git remote get-url --push origin | sed "s/.*@//")
git remote add housekeeper "https://gitlab-ci-token:${HOUSEKEEPER_GITLAB_API_TOKEN}@${origin_remote}"

# Housekeeper needs the master branch to branch from.
git fetch housekeeper master
git branch master housekeeper/master

cmd="bundle exec gitlab-housekeeper -k Keeps::GenerateRubocopTodos"
echo "Running '${cmd}'"

eval "${cmd}"
