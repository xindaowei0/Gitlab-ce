#!/usr/bin/env node

import fs from 'node:fs';
import { styleText } from 'node:util';
import { program } from 'commander';
import {
  isFileExcluded,
  migrateCSSUtils,
  migrateMediaQueries,
} from './lib/container_queries_migration.mjs';

program.argument('<files...>').parse();

function getFileContents(file) {
  return fs.readFileSync(file, 'utf-8');
}

function writeFileContents(file, contents) {
  return fs.writeFileSync(file, contents, 'utf-8');
}

function processFiles(files) {
  const counts = {
    ignored: 0,
    migrated: 0,
    not_supported: 0,
    total: 0,
  };

  files.forEach((file) => {
    counts.total += 1;
    if (isFileExcluded(file)) {
      console.log(`\`${file}\` is ignored by an exclusion pattern.`);
      counts.ignored += 1;
      return;
    }
    let contents = getFileContents(file);
    if (
      file.endsWith('.vue') ||
      file.endsWith('.js') ||
      file.endsWith('.haml') ||
      file.endsWith('.rb')
    ) {
      contents = migrateCSSUtils(contents);
      counts.migrated += 1;
    } else if (file.endsWith('.scss')) {
      contents = migrateMediaQueries(contents);
      counts.migrated += 1;
    } else {
      console.log(`File ${file} is not supported.`);
      counts.not_supported += 1;
    }
    writeFileContents(file, contents);
  });

  return counts;
}

function main() {
  const counts = processFiles(program.args);

  console.log(`\nProcessed ${counts.total} files`);
  console.log(styleText('green', `${counts.migrated} files migrated`));
  console.log(styleText('yellow', `${counts.ignored} files ignored`));
  console.log(styleText('red', `${counts.not_supported} not supported`));
}

main();
