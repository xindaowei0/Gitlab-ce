#!/usr/bin/env bash

# shellcheck disable=SC2059

# Exit handling
function onexit_err() {
  local exit_status=${1:-$?}
  printf "\n❌❌❌ script failed ❌❌❌\n"
  exit "${exit_status}"
}
trap onexit_err ERR
set -o errexit

files_for_fast=($(git grep -l -E '^require .fast_spec_helper' -- '**/*_spec.rb'))
# TIP: Add '--format=documentation --order=stable' when debugging flaky interaction between specs
bin/rspec --format=documentation --order=stable --tag=~uses_fast_spec_helper_but_runs_slow "${files_for_fast[@]}"
bin/rspec --tag=uses_fast_spec_helper_but_runs_slow --tag=~fails_if_sidekiq_not_configured "${files_for_fast[@]}"
