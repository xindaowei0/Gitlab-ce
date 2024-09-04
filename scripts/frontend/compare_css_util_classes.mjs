#!/usr/bin/env node

/* eslint-disable import/extensions */
import { convertUtilsToCSSInJS } from './tailwind_all_the_way.mjs';

console.log('# Converting legacy styles to CSS-in-JS definitions');

const { stats, rules } = await convertUtilsToCSSInJS();
let failures = 0;

if (stats.hardcodedColors || stats.potentialMismatches) {
  console.warn(`Some utils are not properly mapped`);
  failures += 1;
}

console.log('# Checking whether legacy GitLab utility classes are used');

const keys = new Set(Object.keys(rules));

if (keys.size > 0) {
  console.warn('You are introducing legacy utilities:');
  console.warn(
    `\t${Array.from(keys)
      .map((x) => x.replace(/^\./, '.gl-'))
      .sort()
      .join('\n\t')}`,
  );
  console.warn('Please migrate them to tailwind utilities:');
  console.warn('https://gitlab.com/gitlab-org/gitlab-ui/-/blob/main/doc/tailwind-migration.md');
  failures += 1;
}

if (failures) {
  process.exitCode = 1;
} else {
  console.log('# All good – Happiness. May the tailwind boost your journey');
}
