import path from 'node:path';
import fs from 'node:fs';
import { ESLint } from 'eslint';
import { program } from 'commander';
import * as prettier from 'prettier';
import kebabCase from 'lodash/kebabCase.js';
import camelCase from 'lodash/camelCase.js';
import eslintConfig from '../../eslint.config.mjs';

const ROOT_PATH = path.resolve(import.meta.dirname, '../../');

function createESLintInstance(overrideConfig) {
  return new ESLint({ overrideConfigFile: true, overrideConfig, fix: false });
}

function lint(eslint, filePaths) {
  return eslint.lintFiles(filePaths);
}

function getConfigForRule(rule) {
  let configHasRule = false;
  const newConfig = eslintConfig.map((config) => {
    // We preserve existing configs for the rule so that we don't add valid files to the todo file.
    // However, we bypass configs that disabled the rule as those are likely the todo files themselves.
    const hasRuleDefinition = config.rules?.[rule] && config.rules[rule] !== 'off';
    if (hasRuleDefinition) {
      configHasRule = true;
      return {
        ...config,
        rules: {
          [rule]: config.rules[rule],
        },
      };
    }
    return {
      ...config,
      rules: {},
    };
  });

  if (configHasRule) {
    return newConfig;
  }
  return null;
}

function getOffendingFiles(results, rule) {
  return results.reduce((acc, result) => {
    const hasRuleError = result.messages.some((message) => message.ruleId === rule);
    if (hasRuleError) {
      acc.push(result.filePath);
    }
    return acc;
  }, []);
}

async function writeTodoFile(rule, offendingFiles) {
  const slugifiedRule = kebabCase(rule);
  const todoFileName = `${slugifiedRule}.mjs`;
  const camelCasedRule = camelCase(rule);
  const relativePaths = offendingFiles.map((file) => path.relative(ROOT_PATH, file));

  const newConfig = `
    export default {
      files: [${relativePaths.map((relativePath) => `'${relativePath}'`).join(',\n')}],
      rules: {
        '${rule}': 'off',
      },
    }
    `;

  const options = await prettier.resolveConfig(path.join(ROOT_PATH, '.prettierrc'));
  const formattedOutput = await prettier.format(newConfig, { ...options, parser: 'babel' });

  const todoFilePath = path.join(ROOT_PATH, '.eslint_todo', todoFileName);
  fs.writeFileSync(todoFilePath, formattedOutput);

  const indexFilePath = path.join(ROOT_PATH, '.eslint_todo', 'index.mjs');
  const indexFileContent = fs.readFileSync(indexFilePath, { encoding: 'utf-8' });
  console.log(indexFileContent);
  if (!indexFileContent.match(camelCasedRule)) {
    const exportStatement = `export { default as ${camelCasedRule} } from './${todoFileName}';`;
    const newIndexFileContent = `${indexFileContent}\n${exportStatement}`;
    const formattedNewIndexFileContent = await prettier.format(newIndexFileContent, {
      ...options,
      parser: 'babel',
    });
    fs.writeFileSync(indexFilePath, formattedNewIndexFileContent);
  }
}

async function main() {
  program
    .description(
      'Generates a todo file to skip linting on offending files for a specific ESLint rule.',
    )
    .argument('<rule>')
    .parse(process.argv);
  const [rule] = program.args;

  const overrideConfig = getConfigForRule(rule);

  if (overrideConfig === null) {
    console.error(
      `The rule \`${rule}\` could not be found in the ESLint configuration. It needs to be enabled before generating a todo file.`,
    );
    process.exitCode = 1;
  }

  const eslint = createESLintInstance(overrideConfig);
  const results = await lint(eslint, [
    './app/assets/javascripts/**/*.{js,vue}',
    './ee/app/assets/javascripts/**/*.{js,vue}',
    'scripts/**/*.{mjs,js}',
  ]);

  const offendingFiles = getOffendingFiles(results, rule);
  if (offendingFiles.length > 0) {
    await writeTodoFile(rule, offendingFiles);
  } else {
    console.error('No offenses found. Delete any existing todo file if it is not needed anymore.');
    process.exitCode = 1;
  }
}

main();
