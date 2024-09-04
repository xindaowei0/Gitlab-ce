/** @type {import('@graphql-codegen/cli').CodegenConfig} */
// eslint-disable-next-line import/no-commonjs
module.exports = {
  schema: 'tmp/tests/graphql/gitlab_schema.graphql',
  // eslint-disable-next-line @gitlab/require-i18n-strings
  documents: [
    'app/assets/javascripts/ci/pipeline_details/jobs/graphql/queries/get_pipeline_jobs.query.graphql',
    'app/assets/javascripts/graphql_shared/fragments/page_info.fragment.graphql',
  ],
  generates: {
    './app/assets/javascripts/graphql_shared/types.d.ts': {
      plugins: ['typescript', 'typescript-operations'],
    },
  },
};
