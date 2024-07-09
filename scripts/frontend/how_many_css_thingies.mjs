/* eslint-disable no-await-in-loop */

import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import glob from 'glob';

const EQUIV_FILE = path.resolve(
  path.dirname(fileURLToPath(import.meta.url)),
  'scripts/frontend/tailwind_equivalents.json',
);

const equivalents = JSON.parse(await readFile(EQUIV_FILE, 'utf-8'));

const allSCSS = glob.sync('{ee/,}app/assets/stylesheets/**/*.scss');

let count = 0;
for (const filePath of allSCSS) {
  const content = await readFile(filePath, 'utf-8');

  for (const className of Object.keys(equivalents)) {
    if (content.includes(`.${className}`)) {
      count += 1;
      console.log(`${filePath} includes ${className}`);
    }
  }
}

console.warn(`Found ${count} candidates`);
