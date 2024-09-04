#!/usr/bin/env node

/* eslint-disable import/extensions */

import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import _ from 'lodash';
import postcss from 'postcss';
import tailwindPlugin from 'tailwindcss/plugin.js';
import tailwindcss from 'tailwindcss/lib/plugin.js';
import tailwindConfig from '../../config/tailwind.config.js';
import {
  classesWithRawColors,
  extractRules,
  loadCSSFromFile,
  mismatchAllowList,
  normalizeCssInJSDefinition,
} from './lib/tailwind_migration.mjs';
import { compileAllStyles } from './lib/compile_css.mjs';

const PATH_TO_FILE = path.resolve(fileURLToPath(import.meta.url));
const ROOT_PATH = path.resolve(path.dirname(PATH_TO_FILE), '../../');
const tempDir = path.join(ROOT_PATH, 'config', 'helpers', 'tailwind');
const allUtilitiesFile = path.join(tempDir, './all_utilities.haml');
const tailwindSource = path.join(ROOT_PATH, 'app/assets/stylesheets/tailwind.css');

/**
 * Writes the CSS in Js in compatibility mode. We write all the utils and we surface things we might
 * want to look into (hardcoded colors, definition mismatches).
 *
 * @param {string} tailwindClasses
 * @param {Object} oldUtilityDefinitionsRaw
 */
async function toCompatibilityUtils(tailwindClasses, oldUtilityDefinitionsRaw) {
  const oldUtilityDefinitions = _.clone(oldUtilityDefinitionsRaw);

  const tailwindDefinitions = extractRules(tailwindClasses);

  const deleted = [];
  const mismatches = [];

  for (const definition of Object.keys(tailwindDefinitions)) {
    if (
      mismatchAllowList.includes(definition) ||
      normalizeCssInJSDefinition(oldUtilityDefinitions[definition]) ===
        normalizeCssInJSDefinition(tailwindDefinitions[definition])
    ) {
      delete oldUtilityDefinitions[definition];
      deleted.push(definition);
    } else if (oldUtilityDefinitions[definition]) {
      console.log(`Found ${definition} in both, but they don't match:`);
      console.log(`\tOld: ${JSON.stringify(oldUtilityDefinitions[definition])}`);
      console.log(`\tNew: ${JSON.stringify(tailwindDefinitions[definition])}`);
      mismatches.push([
        definition,
        oldUtilityDefinitions[definition],
        tailwindDefinitions[definition],
      ]);
      delete oldUtilityDefinitions[definition];
    }
  }

  console.log(
    `Deleted exact matches:\n\t${_.chunk(deleted, 4)
      .map((n) => n.join(' '))
      .join('\n\t')}`,
  );

  const hardcodedColors = _.pick(oldUtilityDefinitions, classesWithRawColors);
  const safeToUse = _.omit(oldUtilityDefinitions, classesWithRawColors);

  const stats = {
    exactMatches: deleted.length,
    potentialMismatches: Object.keys(mismatches).length,
    hardcodedColors: Object.keys(hardcodedColors).length,
    safeToUseLegacyUtils: Object.keys(safeToUse).length,
  };

  if (stats.potentialMismatches) {
    console.warn(`${stats.potentialMismatches} classes with potential mismatches: `);
    console.warn(JSON.stringify(mismatches, null, 2));
  }

  if (stats.hardcodedColors) {
    console.warn(`${stats} classes with hardcoded colors: `);
    console.warn(JSON.stringify(hardcodedColors, null, 2));
  }

  return { stats, safeToUse };
}

/**
 * Writes only the style definitions we actually need.
 */
export async function toMinimalUtilities(safeToUse) {
  const { css: tailwindClasses } = await postcss([
    tailwindcss({
      ...tailwindConfig,
      // We must ensure the GitLab UI plugin is disabled during this run so that whatever it defines
      // is purged out of the CSS-in-Js.
      presets: [
        {
          ...tailwindConfig.presets[0],
          plugins: [],
        },
      ],
      // Disable all core plugins, all we care about are the legacy utils
      // that are provided via addUtilities.
      corePlugins: [],
      plugins: [
        tailwindPlugin(({ addUtilities }) => {
          addUtilities(safeToUse);
        }),
      ],
    }),
  ]).process('@tailwind utilities;', { map: false, from: undefined });

  const rules = extractRules(tailwindClasses);

  return { rules };
}

/**
 *
 */
export async function convertUtilsToCSSInJS() {
  console.log('# Compiling legacy styles');

  await compileAllStyles({
    style: 'expanded',
    filter: (source) => source.includes('application_utilities_to_be_replaced'),
  });

  await mkdir(tempDir, { recursive: true });

  const oldUtilityDefinitions = extractRules(
    loadCSSFromFile('app/assets/builds/application_utilities_to_be_replaced.css'),
    { convertColors: true },
  );

  // Write out all found css classes in order to run tailwind on it.
  await writeFile(
    allUtilitiesFile,
    Object.keys(oldUtilityDefinitions)
      .map((clazz) => {
        return (
          // Add `gl-` prefix to all classes
          // eslint-disable-next-line @gitlab/tailwind
          `.gl-${clazz.substring(1)}`
            // replace the escaped `\!` with !
            .replace(/\\!/g, '!')
        );
      })
      .join('\n'),
    'utf-8',
  );

  const { css: tailwindClasses } = await postcss([
    tailwindcss({
      ...tailwindConfig,
      // We only want to generate the utils based on the fresh
      // allUtilitiesFile
      content: [allUtilitiesFile],
      // We are disabling all plugins to prevent the CSS-in-Js import from causing trouble.
      // The GitLab UI preset still registers its own plugin, which we need to define legitimate
      // custom utils.
      plugins: [],
    }),
  ]).process(await readFile(tailwindSource, 'utf-8'), { map: false, from: undefined });

  const { stats, safeToUse } = await toCompatibilityUtils(tailwindClasses, oldUtilityDefinitions);

  console.log('# Reducing utility definitions to minimally used');
  const { rules } = await toMinimalUtilities(safeToUse);
  console.log(
    `Went from ${stats.safeToUseLegacyUtils} => ${Object.keys(rules).length} utility classes`,
  );

  return { rules, stats };
}
