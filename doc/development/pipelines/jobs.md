---
stage: none
group: Development Analytics
info: Any user with at least the Maintainer role can merge updates to this content. For details, see https://docs.gitlab.com/ee/development/development_processes.html#development-guidelines-review.
---

# GitLab project pipeline jobs

The GitLab project pipeline configuration defines 329 distinct jobs. They are defined in YAML files found in `.gitlab/ci/`.

The conditions determining when and how these jobs run are defined in the `.gitlab/ci/rules.gitlab-ci.yml` file.

## AI Gateway Tagging

See [`.gitlab/ci/aigw-tagging.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/aigw-tagging.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `trigger-ai-gateway-tagging` | _None._ |

## Benchmark

See [`.gitlab/ci/benchmark.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/benchmark.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `benchmark-markdown` | _None._ |

## Build Images

See [`.gitlab/ci/build-images.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/build-images.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `build-assets-image` | NOTE: release-tools verifies the presence on this job for a commit that is candidate to an auto-deploy package. This job name can't be changed without changing the code in release-tools. |
| `build-assets-image as-if-foss` | _None._ |
| `build-gdk-image` | _None._ |
| `build-qa-image` | This image is used by: <br> - The `e2e:test-on-omnibus` child pipeline test stage jobs <br> See https://docs.gitlab.com/ee/development/testing_guide/end_to_end/index.html#testing-code-in-merge-requests for more details. |
| `build-qa-image as-if-foss` | _None._ |
| `retag-gdk-image` | _None._ |

## Caching

See [`.gitlab/ci/caching.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/caching.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `cache-assets:production` | _None._ |
| `cache-assets:test` | _None._ |
| `cache-workhorse` | _None._ |
| `packages-cleanup` | _None._ |

## Database

See [`.gitlab/ci/database.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/database.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `db:backup_and_restore` | _None._ |
| `db:backup_and_restore single-db` | _None._ |
| `db:backup_and_restore single-db-ci-connection` | _None._ |
| `db:backup_and_restore single-db-sec-connection` | _None._ |
| `db:check-migrations` | _None._ |
| `db:check-migrations-single-db` | _None._ |
| `db:check-schema` | _None._ |
| `db:check-schema-single-db` | _None._ |
| `db:check-schema-single-db-ci-connection` | _None._ |
| `db:check-schema-single-db-sec-connection` | _None._ |
| `db:docs-up-to-date` | _None._ |
| `db:gitlabcom-database-testing` | _None._ |
| `db:migrate-non-superuser` | _None._ |
| `db:migrate:multi-version-upgrade` | https://docs.gitlab.com/ee/development/database/dbmigrate_multi_version_upgrade_job.html |
| `db:migrate:multi-version-upgrade-pg13` | Validate minimum Postgres version supported by GitLab |
| `db:migrate:reset` | _None._ |
| `db:migrate:reset single-db` | _None._ |
| `db:migrate:reset single-db-ci-connection` | _None._ |
| `db:migrate:reset single-db-sec-connection` | _None._ |
| `db:post_deployment_migrations_validator` | _None._ |
| `db:post_deployment_migrations_validator-single-db` | _None._ |
| `db:post_deployment_migrations_validator-single-db-ci-connection` | _None._ |
| `db:post_deployment_migrations_validator-single-db-sec-connection` | _None._ |
| `db:rollback` | _None._ |
| `db:rollback geo` | _None._ |
| `db:rollback single-db` | _None._ |
| `db:rollback single-db-ci-connection` | _None._ |
| `db:rollback single-db-sec-connection` | _None._ |

## Dev Fixtures

See [`.gitlab/ci/dev-fixtures.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/dev-fixtures.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `run-dev-fixtures` | _None._ |
| `run-dev-fixtures-ee` | _None._ |

## Docs

See [`.gitlab/ci/docs.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/docs.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `docs code_quality` | _None._ |
| `docs-lint deprecations-and-removals` | _None._ |
| `docs-lint links` | _None._ |
| `docs-lint markdown` | _None._ |
| `docs-lint pipeline-jobs` | Check that the `doc/development/pipelines/jobs.md` file, which documents all CI jobs in this project, is up to date. <br> To update the file, run `bundle exec gitlab:docs:compile_pipeline_jobs`. |
| `docs-lint redirects` | _None._ |
| `review-docs-cleanup` | Cleanup remote environment of gitlab-docs |
| `review-docs-deploy` | Always trigger a docs build in gitlab-docs only on docs-only branches. Useful to preview the docs changes live. |
| `review-docs-hugo-cleanup` | Cleanup remote environment of gitlab-org/technical-writing-group/gitlab-docs-hugo |
| `review-docs-hugo-deploy` | Deploy documentation review app by using GitLab Docs Hugo project (gitlab-org/technical-writing-group/gitlab-docs-hugo) |
| `ui-docs-links lint` | _None._ |

## FOSS

See [`.gitlab/ci/as-if-foss.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/as-if-foss.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `delete-as-if-foss-branch` | _None._ |
| `delete-as-if-foss-environment` | We can only delete the environment after it's stopped, therefore we need to use another job to delete the environment, not in the job where it's stopping the environment. See: https://docs.gitlab.com/ee/ci/environments/#delete-an-environment |
| `prepare-as-if-foss-branch` | _None._ |
| `prepare-as-if-foss-env` | _None._ |
| `start-as-if-foss` | _None._ |

## Frontend

See [`.gitlab/ci/frontend.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/frontend.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `compile-production-assets` | _None._ |
| `compile-production-assets as-if-foss` | _None._ |
| `compile-storybook` | _None._ |
| `compile-test-assets` | _None._ |
| `coverage-frontend` | _None._ |
| `graphql-schema-dump` | _None._ |
| `jest` | _None._ |
| `jest predictive` | _None._ |
| `jest vue3` | _None._ |
| `jest vue3 check quarantined` | _None._ |
| `jest vue3 check quarantined predictive` | _None._ |
| `jest vue3 mr` | _None._ |
| `jest vue3 predictive` | _None._ |
| `jest-build-cache` | _None._ |
| `jest-build-cache-vue3-ensure-compilable-sfcs` | _None._ |
| `jest-integration` | _None._ |
| `jest-linters` | _None._ |
| `jest-snapshot-vue3` | _None._ |
| `jest-with-fixtures` | _None._ |
| `jest-with-fixtures predictive` | _None._ |
| `jest-with-fixtures vue3` | _None._ |
| `jest-with-fixtures vue3 check quarantined` | _None._ |
| `jest-with-fixtures vue3 check quarantined predictive` | _None._ |
| `jest-with-fixtures vue3 mr` | _None._ |
| `jest-with-fixtures vue3 predictive` | _None._ |
| `retrieve-frontend-fixtures` | _None._ |
| `rspec-all frontend_fixture` | Builds FOSS, and EE fixtures in the EE project. Builds FOSS fixtures in the FOSS project. |
| `update-assets-compile-production-cache` | _None._ |
| `update-assets-compile-test-cache` | _None._ |
| `update-storybook-yarn-cache` | _None._ |
| `upload-frontend-fixtures` | Uploads EE fixtures in the EE project. Uploads FOSS fixtures in the FOSS project. |
| `upload-graphql-schema-dump` | _None._ |
| `webpack-dev-server` | _None._ |

## GraphQL

See [`.gitlab/ci/graphql.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/graphql.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `graphql-verify` | Verifies that the GraphQL models, schema, and generated docs are valid and up to date. |

## Mailroom

See [`.gitlab/ci/mailroom.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/mailroom.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `mailroom-config-validate` | Validates the `mail_room` config file at `config/mail_room.yml`. |

## Memory

See [`.gitlab/ci/memory.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/memory.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `memory-on-boot` | Show memory usage caused by invoking require per gem. Hits the app with one request to ensure that any last minute require-s have been called. The application is booted in `production` environment. All tests are run without a webserver (directly using Rack::Mock by default). |

## Notify

See [`.gitlab/ci/notify.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/notify.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `notify-test-on-omnibus-failure` | Posts a comment to the MR if the `e2e:test-on-omnibus-ee` pipeline has failed jobs. This is relevant because the pipeline is allowed to fail due to flakiness. |

## Observability Backend

See [`.gitlab/ci/observability-backend.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/observability-backend.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `e2e:observability-backend` | e2e:observability-backend uses $CI_COMMIT_REF_NAME to checkout a branch in gitlab-org/opstrace/opstrace with the same name as the branch in this repo. Because opstrace is a different codebase, we match branch names without commit SHA. |
| `e2e:observability-backend-main-branch` | e2e:observability-backend-main-branch will trigger an e2e test pipeline that checks out GitLab to $CI_COMMIT_SHA and Opstrace to the latest commit on main branch. |

## Pages

See [`.gitlab/ci/pages.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/pages.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `pages` | _None._ |

## Pre Merge

See [`.gitlab/ci/pre-merge.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/pre-merge.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `pre-merge-checks` | _None._ |

## Preflight

See [`.gitlab/ci/preflight.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/preflight.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `bundle-size-review` | _None._ |
| `no-ee-check` | _None._ |
| `no-jh-check` | _None._ |
| `pipeline-tier-1` | _None._ |
| `pipeline-tier-2` | _None._ |
| `pipeline-tier-3` | _None._ |
| `qa:selectors` | _None._ |
| `rails-production-server-boot-puma-cng` | Test the puma configuration present in https://gitlab.com/gitlab-org/build/CNG/-/raw/master/gitlab-webservice/configuration/puma.rb |
| `rails-production-server-boot-puma-example` | Test the puma configuration present in `config/puma.rb.example` |
| `ruby_syntax` | _None._ |

## QA

See [`.gitlab/ci/qa.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/qa.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `cache-cng-gems` | _None._ |
| `cache-qa-gems` | = /qa caching = |
| `cache-qa-gems-e2e-runners` | E2E runners have separate infra setup and different cache bucket |
| `e2e:code-suggestions-eval` | _None._ |
| `e2e:code-suggestions-eval-results` | _None._ |
| `e2e:fulfillment-quarantine-report` | _None._ |
| `e2e:test-on-cng` | _None._ |
| `e2e:test-on-gdk` | _None._ |
| `e2e:test-on-omnibus-ce` | _None._ |
| `e2e:test-on-omnibus-ee` | = E2E testing = If a rename is required for this job, please notify the Delivery team (`@gitlab-org/delivery`) |
| `e2e:test-on-omnibus-ee-nightly` | _None._ |
| `e2e:test-product-analytics` | _None._ |
| `qa:cng-lint` | _None._ |
| `qa:metadata-lint` | = /qa linting and unit testing = |
| `qa:rspec-cng` | _None._ |
| `qa:rspec-internal` | _None._ |

## Rails

See [`.gitlab/ci/rails.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/rails.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `fail-pipeline-early` | _None._ |
| `gitlab:clickhouse:rollback:main` | _None._ |
| `gitlab:setup` | _None._ |
| `rspec background_migration pg14` | _None._ |
| `rspec background_migration pg14 no_gitaly_transactions` | _None._ |
| `rspec background_migration pg14 praefect` | _None._ |
| `rspec background_migration pg14 single-db` | _None._ |
| `rspec background_migration pg14 single-db-ci-connection` | _None._ |
| `rspec background_migration pg15` | _None._ |
| `rspec background_migration pg16` | _None._ |
| `rspec ci-config-validation branch-pipelines` | _None._ |
| `rspec ci-config-validation mr-pipelines` | _None._ |
| `rspec ci-config-validation pipeline-labels` | _None._ |
| `rspec fail-fast` | _None._ |
| `rspec fast_spec_helper` | _None._ |
| `rspec integration pg14` | _None._ |
| `rspec integration pg14 no_gitaly_transactions` | _None._ |
| `rspec integration pg14 praefect` | _None._ |
| `rspec integration pg14 single-db` | _None._ |
| `rspec integration pg14 single-db-ci-connection` | _None._ |
| `rspec integration pg14 single-db-sec-connection` | _None._ |
| `rspec integration pg14 single-redis` | _None._ |
| `rspec integration pg15` | _None._ |
| `rspec integration pg16` | _None._ |
| `rspec migration pg14` | _None._ |
| `rspec migration pg14 no_gitaly_transactions` | Test jobs that run without Gitaly's transactions enabled. These will be removed once transactions are always in use in Gitaly. |
| `rspec migration pg14 praefect` | _None._ |
| `rspec migration pg14 single-db` | _None._ |
| `rspec migration pg14 single-db-ci-connection` | _None._ |
| `rspec migration pg15` | EE: default refs (MRs, default branch, schedules) jobs # <br>  EE/FOSS: default branch nightly scheduled jobs # PG15 |
| `rspec migration pg16` | PG16 |
| `rspec rspec-ee-pg14-rerun-previous-failed-tests` | _None._ |
| `rspec rspec-pg14-rerun-previous-failed-tests` | _None._ |
| `rspec system pg14` | _None._ |
| `rspec system pg14 no_gitaly_transactions` | _None._ |
| `rspec system pg14 praefect` | _None._ |
| `rspec system pg14 single-db` | _None._ |
| `rspec system pg14 single-db-ci-connection` | _None._ |
| `rspec system pg14 single-db-sec-connection` | _None._ |
| `rspec system pg14 single-redis` | _None._ |
| `rspec system pg15` | _None._ |
| `rspec system pg16` | _None._ |
| `rspec unit clickhouse` | _None._ |
| `rspec unit pg14` | _None._ |
| `rspec unit pg14 no_gitaly_transactions` | _None._ |
| `rspec unit pg14 praefect` | _None._ |
| `rspec unit pg14 single-db` | _None._ |
| `rspec unit pg14 single-db-ci-connection` | _None._ |
| `rspec unit pg14 single-db-sec-connection` | _None._ |
| `rspec unit pg14 single-redis` | _None._ |
| `rspec unit pg15` | _None._ |
| `rspec unit pg16` | _None._ |
| `rspec-ee background_migration pg14` | _None._ |
| `rspec-ee background_migration pg14 no_gitaly_transactions` | _None._ |
| `rspec-ee background_migration pg14 praefect` | _None._ |
| `rspec-ee background_migration pg14 single-db` | _None._ |
| `rspec-ee background_migration pg14 single-db-ci-connection` | _None._ |
| `rspec-ee background_migration pg14 single-db-sec-connection` | _None._ |
| `rspec-ee background_migration pg15` | _None._ |
| `rspec-ee background_migration pg16` | _None._ |
| `rspec-ee fail-fast` | _None._ |
| `rspec-ee integration pg14` | _None._ |
| `rspec-ee integration pg14 es8` | _None._ |
| `rspec-ee integration pg14 no_gitaly_transactions` | _None._ |
| `rspec-ee integration pg14 opensearch1` | _None._ |
| `rspec-ee integration pg14 opensearch2` | _None._ |
| `rspec-ee integration pg14 single-db` | _None._ |
| `rspec-ee integration pg14 single-db-ci-connection` | _None._ |
| `rspec-ee integration pg14 single-db-sec-connection` | _None._ |
| `rspec-ee integration pg14 single-redis` | _None._ |
| `rspec-ee integration pg15` | _None._ |
| `rspec-ee integration pg15 es8` | _None._ |
| `rspec-ee integration pg15 opensearch1` | _None._ |
| `rspec-ee integration pg15 opensearch2` | _None._ |
| `rspec-ee integration pg16` | _None._ |
| `rspec-ee migration pg14` | _None._ |
| `rspec-ee migration pg14 no_gitaly_transactions` | _None._ |
| `rspec-ee migration pg14 praefect` | _None._ |
| `rspec-ee migration pg14 single-db` | _None._ |
| `rspec-ee migration pg14 single-db-ci-connection` | _None._ |
| `rspec-ee migration pg14 single-db-sec-connection` | _None._ |
| `rspec-ee migration pg15` | _None._ |
| `rspec-ee migration pg16` | PG16 |
| `rspec-ee system custom-models pg14` | _None._ |
| `rspec-ee system pg14` | _None._ |
| `rspec-ee system pg14 es8` | _None._ |
| `rspec-ee system pg14 no_gitaly_transactions` | _None._ |
| `rspec-ee system pg14 opensearch1` | _None._ |
| `rspec-ee system pg14 opensearch2` | _None._ |
| `rspec-ee system pg14 single-db` | _None._ |
| `rspec-ee system pg14 single-db-ci-connection` | _None._ |
| `rspec-ee system pg14 single-db-sec-connection` | _None._ |
| `rspec-ee system pg14 single-redis` | _None._ |
| `rspec-ee system pg15` | _None._ |
| `rspec-ee system pg15 es8` | _None._ |
| `rspec-ee system pg15 opensearch1` | _None._ |
| `rspec-ee system pg15 opensearch2` | _None._ |
| `rspec-ee system pg16` | _None._ |
| `rspec-ee unit clickhouse` | _None._ |
| `rspec-ee unit gitlab-duo-chat-qa pg14` | _None._ |
| `rspec-ee unit gitlab-duo-chat-qa-fast pg14` | _None._ |
| `rspec-ee unit gitlab-duo-chat-zeroshot pg14` | _None._ |
| `rspec-ee unit pg14` | _None._ |
| `rspec-ee unit pg14 es8` | _None._ |
| `rspec-ee unit pg14 no_gitaly_transactions` | _None._ |
| `rspec-ee unit pg14 opensearch1` | EE/FOSS: default branch nightly scheduled jobs # <br>  EE: default branch nightly scheduled jobs # PG14 |
| `rspec-ee unit pg14 opensearch2` | _None._ |
| `rspec-ee unit pg14 single-db` | _None._ |
| `rspec-ee unit pg14 single-db-ci-connection` | _None._ |
| `rspec-ee unit pg14 single-db-sec-connection` | _None._ |
| `rspec-ee unit pg14 single-redis` | _None._ |
| `rspec-ee unit pg15` | _None._ |
| `rspec-ee unit pg15 es8` | _None._ |
| `rspec-ee unit pg15 opensearch1` | PG15 |
| `rspec-ee unit pg15 opensearch2` | _None._ |
| `rspec-ee unit pg16` | _None._ |
| `rspec-ee:predictive:trigger` | _None._ |
| `rspec-ee:predictive:trigger single-db` | _None._ |
| `rspec-ee:predictive:trigger single-db-ci-connection` | _None._ |
| `rspec-predictive:pipeline-generate` | EE/FOSS: default refs (MRs, default branch, schedules) jobs # <br>  EE: default refs (MRs, default branch, schedules) jobs # |
| `rspec:artifact-collector ee remainder` | _None._ |
| `rspec:artifact-collector ee remainder single-redis` | _None._ |
| `rspec:artifact-collector ee unit` | _None._ |
| `rspec:artifact-collector ee unit single-redis` | _None._ |
| `rspec:artifact-collector part-a` | _None._ |
| `rspec:artifact-collector part-b` | _None._ |
| `rspec:artifact-collector remainder single-redis` | _None._ |
| `rspec:artifact-collector system single-redis` | _None._ |
| `rspec:artifact-collector unit` | _None._ |
| `rspec:artifact-collector unit single-redis` | _None._ |
| `rspec:coverage` | _None._ |
| `rspec:feature-flags` | _None._ |
| `rspec:flaky-tests-report` | _None._ |
| `rspec:merge-auto-explain-logs` | _None._ |
| `rspec:predictive:trigger` | _None._ |
| `rspec:predictive:trigger single-db` | _None._ |
| `rspec:predictive:trigger single-db-ci-connection` | _None._ |
| `rspec:undercoverage` | _None._ |
| `setup-test-env` | EE/FOSS: default refs (MRs, default branch, schedules) jobs # |
| `setup-test-env-fips` | _None._ |
| `update-gitaly-binaries-cache` | _None._ |
| `update-gitaly-binaries-cache-fips` | _None._ |
| `update-ruby-gems-coverage-cache-push` | _None._ |
| `update-setup-test-env-cache` | _None._ |
| `update-setup-test-env-cache-fips` | _None._ |

## Release Environments

See [`.gitlab/ci/release-environments.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/release-environments.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `start-release-environments-security-pipeline` | _None._ |

## Releases

See [`.gitlab/ci/releases.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/releases.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `sync-security-branch` | _None._ |
| `sync-stable-branch` | _None._ |

## Reports

See [`.gitlab/ci/reports.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/reports.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `gemnasium-dependency_scanning` | _None._ |
| `gemnasium-python-dependency_scanning` | _None._ |
| `package_hunter-bundler` | _None._ |
| `package_hunter-yarn` | _None._ |
| `pajamas_adoption` | _None._ |
| `secret_detection` | _None._ |
| `semgrep-sast` | _None._ |
| `xray_scan` | _None._ |

## Review

See [`.gitlab/ci/review.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/review.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `review-cleanup` | _None._ |
| `review-gcp-quotas-checks` | _None._ |
| `review-k8s-resources-count-checks` | _None._ |
| `review-stop` | _None._ |
| `start-review-app-pipeline` | _None._ |

## Setup

See [`.gitlab/ci/setup.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/setup.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `cache gems` | Insurance in case a gem needed by one of our releases gets yanked from rubygems.org in the future. |
| `clone-gitlab-repo` | Clones the GitLab repository and exposes it as artifact. This reduces the load on Gitaly, so not all 200+ jobs per pipeline clone it. |
| `detect-previous-failed-tests` | Detects the test files associated with failed RSpec jobs from the previous MR pipeline. |
| `detect-tests` | For predictive tests, this job detects which tests to run in an MR pipeline based on the file changes. |
| `dont-interrupt-me` | This jobs makes sure this pipeline won't be interrupted! See <https://docs.gitlab.com/ee/ci/yaml/#interruptible&gt;. |
| `e2e-test-pipeline-generate` | Generates the e2e test child pipeline to dynamically evaluate environment variables against the e2e pipeline configuration. |
| `e2e-test-pipeline-generate as-if-foss` | This is the start of the chain of E2E jobs for CE After playing this, it'll follow up with: compile-production-assets as-if-foss -&gt; build-assets-image as-if-foss -\ \-&gt; e2e:test-on-omnibus-ce build-qa-image as-if-foss -/ |
| `generate-frontend-fixtures-mapping` | Generates the mapping of the frontend fixture specs found in `*spec/frontend/fixtures`. |
| `gitlab_git_test` | Ensure that there are no changes in the test repository. <br> See `spec/support/gitlab-git-test.git/README.md` for details. |
| `set-pipeline-name` | Sets the pipeline name to show its tier and options, such as QA. |
| `verify-approvals` | Verifies that we got approval from the AppSec team (if applicable). |
| `verify-tests-yml` | Verify that the `tests.yml` file is correct. We use it with the `test_file_finder` gem to |

## Skip

See [`.gitlab/ci/_skip.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/_skip.yml).

| Name | Description |
| ---- | ----------- |
| `no-op` | no-op pipeline template for skipping whole child pipeline execution |

## Static Analysis

See [`.gitlab/ci/static-analysis.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/static-analysis.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `audit-event-types-verify` | _None._ |
| `custom-roles-verify` | _None._ |
| `ensure-application-settings-have-definition-file` | _None._ |
| `eslint` | _None._ |
| `eslint-docs` | _None._ |
| `feature-flags-usage` | _None._ |
| `generate-apollo-graphql-schema` | _None._ |
| `haml-lint` | _None._ |
| `haml-lint ee` | _None._ |
| `ping-appsec-for-dependency-review` | _None._ |
| `ping-appsec-for-sast-findings` | _None._ |
| `rails-next-dependency-check` | _None._ |
| `rubocop` | _None._ |
| `rubocop-docs` | _None._ |
| `semgrep-appsec-custom-rules` | _None._ |
| `static-analysis` | _None._ |
| `static-verification-with-database` | _None._ |
| `templates-shellcheck` | _None._ |
| `update-static-analysis-cache` | _None._ |

## Test Metadata

See [`.gitlab/ci/test-metadata.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/test-metadata.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `retrieve-tests-metadata` | _None._ |
| `update-tests-metadata` | _None._ |
| `verify-tests-metadata` | _None._ |

## Workhorse

See [`.gitlab/ci/workhorse.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/workhorse.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `workhorse:test fips` | _None._ |
| `workhorse:test go` | _None._ |
| `workhorse:test no_gitaly_transactions` | _None._ |
| `workhorse:test race` | _None._ |
| `workhorse:verify` | _None._ |

## YAML

See [`.gitlab/ci/yaml.gitlab-ci.yml`](https://gitlab.com/gitlab-org/gitlab/-/tree/master/.gitlab/ci/yaml.gitlab-ci.yml).

| Name | Description |
| ---- | ----------- |
| `lint-metrics-yaml` | _None._ |
| `lint-pipeline-yaml` | The jobs below will not use the configuration present in `.yamllint` (it's because of the -d option) <br> Docs: https://yamllint.readthedocs.io/en/stable/configuration.html#custom-configuration-without-a-config-file |
| `lint-yaml` | Yamllint of yaml files. This uses rules from project root `.yamllint`. |


