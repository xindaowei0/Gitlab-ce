import fs from 'fs';
import path from 'path';

import { ErrorWithStack } from 'jest-util';

const fixturesBasePath = path.join(process.cwd(), 'spec', 'javascripts', 'fixtures');

export function getFixture(relativePath) {
  const absolutePath = path.join(fixturesBasePath, relativePath);
  if (!fs.existsSync(absolutePath)) {
    throw new ErrorWithStack(
      `Fixture file ${relativePath} does not exist.

Did you run bin/rake karma:fixtures?`,
      getFixture,
    );
  }

  console.time('fs.readFileSync');
  const fileContent = fs.readFileSync(absolutePath, 'utf8');
  console.timeEnd('fs.readFileSync');
  return fileContent;
}

export const getJSONFixture = relativePath => JSON.parse(getFixture(relativePath));

export const resetHTMLFixture = () => {
  document.body.textContent = '';
};

export const setHTMLFixture = (htmlContent, resetHook = afterEach) => {
  console.time('document.body.outerHTML');
  document.body.outerHTML = htmlContent;
  console.timeEnd('document.body.outerHTML');
  resetHook(resetHTMLFixture);
};

export const loadHTMLFixture = (relativePath, resetHook = afterEach) => {
  console.time('loadHTMLFixture');
  const fileContent = getFixture(relativePath);
  setHTMLFixture(fileContent, resetHook);
  console.timeEnd('loadHTMLFixture');
};
