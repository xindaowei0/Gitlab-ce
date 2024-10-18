const { readFile } = require('node:fs/promises');
const { join } = require('node:path');

function parse(quarantineFileContent) {
  return quarantineFileContent
    .split('\n')
    .map((line) => line.trim())
    .filter((line) => line && !line.startsWith('#'));
}

async function getLocalQuarantinedFiles() {
  const content = await readFile(join(__dirname, 'quarantined_vue3_specs.txt'), {
    encoding: 'UTF-8',
  });

  return parse(content);
}

async function getChangedFiles() {
  const { RSPEC_CHANGED_FILES_PATH, RSPEC_MATCHING_JS_FILES_PATH } = process.env;

  const files = await Promise.all(
    [RSPEC_CHANGED_FILES_PATH, RSPEC_MATCHING_JS_FILES_PATH].map((path) =>
      readFile(path, 'UTF-8').then((content) => content.split(/\s+/).filter(Boolean)),
    ),
  );

  return files.flat();
}

Object.assign(module.exports, {
  parse,
  getLocalQuarantinedFiles,
  getChangedFiles,
});
