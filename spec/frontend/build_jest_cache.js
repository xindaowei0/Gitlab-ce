/**
 * Note: this file does not have a `_spec` suffix, since it should not be
 * executed on a normal test run.
 */

import { join, relative } from 'node:path';
import { glob } from 'glob';

describe("Warm up Jest's module cache", () => {
  const files = glob
    .sync('{ee/,}app/assets/javascripts/**/*.{js,vue,graphql}', {
      ignore: [
        // Try to avoid side effects and unparseable files (e.g., node modules
        // we don't transpile for Jest, like mermaid) by excluding files we
        // normally wouldn't write specs for.
        //
        // The most correct way to do this would be to parse all our spec files
        // and import all files *they* import, but that's a lot more effort.
        '**/app/assets/javascripts/main*.js',
        '**/app/assets/javascripts/{behaviors,pages,entrypoints}/**/*',

        // A dev-only file
        '**/app/assets/javascripts/webpack_non_compiled_placeholder.js',

        // Generated translation files
        '**/app/assets/javascripts/locale/*/app.js',

        // Storybook stories
        '**/*.stories.js',

        // This file imports the `mermaid` node module, which is written in ES
        // module format, and Jest isn't configured to transpile it. It's
        // surprising that we don't have any specs that even transitively
        // import mermaid.
        '**/app/assets/javascripts/lib/mermaid.js',

        // These *should* be in /pages/ 🤷
        '**/app/assets/javascripts/snippet/snippet_show.js',
        '**/app/assets/javascripts/admin/application_settings/setup_metrics_and_profiling.js',
      ],
    })
    .map((path) => relative(__dirname, join(process.cwd(), path)));

  it.each(files)('"%s"', async (file) => {
    try {
      await import(file);
    } catch (error) {
      // Fail the test only if the file cannot be imported. This should only
      // happen only due to a configuration error, e.g., if the file doesn't
      // exist, or we're trying import a file that shouldn't be imported in our
      // test suite, like Storybook story files.
      //
      // The only failures we *do* suppress are runtime errors caused by side
      // effects of the imported files. We don't care about these, since these
      // mean the file was successully imported, which is all we want.
      if (
        // MODULE_NOT_FOUND code is defined here:
        // https://github.com/jestjs/jest/blob/v28.1.3/packages/jest-resolve/src/ModuleNotFoundError.ts#L12.
        error.code === 'MODULE_NOT_FOUND' ||
        error.stack?.includes?.('Jest failed to parse a file')
      ) {
        throw error;
      }
    }

    // Satisfy our requirement that tests must assert something.
    expect(true).toBe(true);
  });
});
