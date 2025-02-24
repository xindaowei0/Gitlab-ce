const { spawn, execSync } = require('child_process');

const getChangedFiles = () => {
  try {
  const TARGET_BRANCH = process.env.CI_MERGE_REQUEST_TARGET_BRANCH || 'master';
    /**
     * --diff-filter=dx shows all changed files excluding deletions and unknown files.
     * See more here: https://git-scm.com/docs/git-diff#Documentation/git-diff.txt-code--diff-filterACDMRTUXBcode
     *
     * git diff origin/${TARGET_BRANCH}...HEAD automatically finds the merge-base and shows changes since the branches
     * diverged
     *
     * Using `...` instead of `..` for comparing TARGET_BRANCH and HEAD because the latter will also show modifications
     * from the $TARGET_BRANCH (default: master) along with our changes. This is not useful for getting quick feedback
     * in Tier1, as the general assumption is that master is stable. If there's a broken master, that can be caught in
     * Tier3 pipelines; it reduces confusion and noise.
     *
     * NOTE: Since we shallow clone the repo, we have to diff against `origin/${TARGET_BRANCH}` instead of just ${TARGET_BRANCH}`
     * to get the proper history
     */
    return execSync(`git diff --name-only --diff-filter=dx origin/${TARGET_BRANCH}...HEAD`)
      .toString()
      .split('\n')
      /**
       * Unlike the wildcard matching rules for files in `eslint.config.js`, we need to be specific here.
       * Since we are running a diff check and explicitly passing files, ONLY the extensions that are
       * configured in the config file should be matched or else ESLint will exit with warnings.
       */
      .filter(file => file.match(/\.(js|mjs|cjs|vue|graphql)$/));

  } catch (err) {
    console.error(`Error finding changed files: ${err.message}`);
    process.exit(1);
    return [];
  }
};

const runEslint = () => {
  const [, , ...args] = process.argv;

  const changedFiles = getChangedFiles();
  console.log("Changed files:", changedFiles);

  const child = spawn(`yarn`, ['internal:eslint', '--no-cache', ...args, ...changedFiles], {
    stdio: 'inherit',
  });

  child.on('exit', (code) => {
    process.exitCode = code;

    if (code === 0) {
      return;
    }
    console.log(`
If you are seeing @graphql-eslint offences, the local GraphQL schema dump might be outdated.
Consider updating it by running \`./scripts/dump_graphql_schema\`.
    `);
  });
};

runEslint();
