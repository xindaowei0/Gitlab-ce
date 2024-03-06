#!/usr/bin/env node

/* eslint-disable import/extensions */

import fs from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

import _ from 'lodash';
import rgbHex from 'rgb-hex';
import postcss from 'postcss';

import tailwindcss from 'tailwindcss/lib/plugin.js';
import tailwindConfig from '../../config/tailwind.config.js';

const ROOT_PATH = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../');
const GITLAB_UI_DIR = path.join(ROOT_PATH, 'node_modules/@gitlab/ui');
const tempDir = path.join(ROOT_PATH, 'config', 'helpers', 'tailwind');
fs.mkdirSync(tempDir, { recursive: true });
const allUtilitiesFile = path.join(tempDir, './all_utilities.haml');

// This is a list of classes where the tailwind and gitlab-ui output have a mismatch
// This might be due to e.g. the usage of custom properties on tailwinds side,
// or the usage of background vs background-image
const mismatchAllowList = [
  // Shadows use some `--tw` attributes, but the output should be the same
  '.shadow-none',
  '.shadow',
  '.shadow-sm',
  '.shadow-md',
  '.shadow-lg',
  // Difference between tailwind and gitlab ui: border-width: 0 vs border: 0
  '.sr-only',
  // tailwind uses --tw-rotate and --tw-translate custom properties
  // the reason for this: To make translate / rotate composable
  // Our utilities would overwrite each other
  '.translate-x-0',
  '.translate-y-0',
  '.rotate-90',
  '.rotate-180',
];

/**
 * A map of hex color codes to CSS variables replacements for utils where we can't
 * confidently automated the substitutions.
 * The keys correspond to a given util's base name obtained with the `selectorToBaseUtilName` helper.
 * Values are a map of hex color codes to CSS variable names.
 * If no replacement is necessary for a given util, the value should be an empty object.
 */
const hardcodedColorsToCSSVarsMap = {
  'animate-skeleton-loader': {
    '#dcdcde': '--gray-100',
    '#ececef': '--gray-50',
  },
  'inset-border-b-2-theme-accent': {
    '#6666c4': '--theme-indigo-500', // This gives us `var(--gl-theme-accent, var(--theme-indigo-500, #6666c4))` which I think is good
  },
  shadow: {}, // This util already uses hardcoded colors in its legacy version
  'shadow-x0-y2-b4-s0': {}, // This util already uses hardcoded colors in its legacy version
  'shadow-sm': {
    '#1f1e2414': '--t-gray-a-08', // The dark theme override does not yet exist
  },
  'shadow-md': {
    '#1f1e2429': '--t-gray-a-16', // The dark theme override does not yet exist
  },
  'shadow-lg': {
    '#1f1e2429': '--t-gray-a-16', // The dark theme override does not yet exist
  },
  'text-contrast-light': {}, // The legacy util references the $white-contrast variable for which we have no dark theme override
  'text-black-normal': {
    '#333': '--gray-900',
  },
  'text-body': {
    '#333238': '--gl-text-color',
  },
  'text-secondary': {
    '#737278': '--gl-text-secondary',
  },
  'border-gray-a-08': {
    '#1f1e2414': '--t-gray-a-08', // The dark theme override does not yet exist
  },
  'inset-border-1-gray-a-08': {
    '#1f1e2414': '--t-gray-a-08', // The dark theme override does not yet exist
  },
  'border-gray-a-24': {
    '#1f1e243d': '--t-gray-a-24', // The dark theme override does not yet exist
  },
  border: {
    '#dcdcde': '--border-color',
  },
  'border-t': {
    '#dcdcde': '--border-color',
  },
  'border-r': {
    '#dcdcde': '--border-color',
  },
  'border-b': {
    '#dcdcde': '--border-color',
  },
  'border-l': {
    '#dcdcde': '--border-color',
  },
};

/**
 * We get all tokens, but ignore the `text` tokens,
 * because the text tokens are correct, semantic tokens, but the values are
 * from our gray scale
 */
const { text, ...rawTokens } = JSON.parse(
  fs.readFileSync(path.join(GITLAB_UI_DIR, 'dist/tokens/json/tokens.json'), 'utf-8'),
);

/**
 * Returns a flat array of token entries in the form:
 *
 * [['#123456','gray-500'],...]
 * @param tokens
 */
function getColorTokens(tokens) {
  // Get
  if (tokens.$type === 'color') {
    return [
      [
        // Normalize rgb(a) values to hex values.
        tokens.value.startsWith('rgb') ? `#${rgbHex(tokens.value)}` : tokens.value,
        tokens.path.join('-'),
      ],
    ];
  }
  if (tokens.$type) {
    return [];
  }

  return Object.values(tokens).flatMap((t) => getColorTokens(t));
}

const colorTokens = Object.fromEntries(getColorTokens(rawTokens));

function readUtilityClasses() {
  const css = fs.readFileSync(
    path.join(ROOT_PATH, 'app/assets/builds/application_utilities.css'),
    'utf-8',
  );

  const startGitLabUIUtils = css.indexOf('GITLAB-UI UTILS-START');

  if (startGitLabUIUtils > 0) {
    return `/* ${css.substring(startGitLabUIUtils)}`;
  }

  return css;
}

const oldUtilityClasses = readUtilityClasses();

function isImportant(selector) {
  return selector.includes('!');
}

function getPseudoClass(selector) {
  const [, ...state] = selector.split(':');
  return state.length ? `&:${state.join(':')}` : '';
}

function getCleanSelector(selector) {
  return selector.replace('gl-', '').replace(/:.*/, '');
}

/**
 * Returns the plain util name from a given selector.
 * Essentially removes the leading dot, breakpoint prefix and important suffix if any.
 *
 * @param {string} cleanSelector The selector from which to extract the util name (should have been cleaned with getCleanSelector first)
 */
function selectorToBaseUtilName(cleanSelector) {
  return cleanSelector.replace(/^\.(sm-|md-|lg-)?/, '').replace(/\\!$/, '');
}

const classesWithRawColors = [];

function normalizeColors(value, cleanSelector) {
  return (
    value
      // Replace rgb and rgba functions with hex syntax
      .replace(/rgba?\([\d ,./]+?\)/g, (rgbaColor) => `#${rgbHex(rgbaColor)}`)
      // Find corresponding token for color
      .replace(/#(?:[a-f\d]{8}|[a-f\d]{6}|[a-f\d]{4}|[a-f\d]{3})/gi, (hexColor) => {
        // transparent rgba hexex
        if (hexColor === '#0000' || hexColor === '#00000000') {
          return 'transparent';
        }
        // We only want to match a color, if the selector contains the color name
        if (colorTokens[hexColor] && cleanSelector.includes(colorTokens[hexColor])) {
          return `var(--${colorTokens[hexColor]}, ${hexColor})`;
        }
        const utilName = selectorToBaseUtilName(cleanSelector);
        const cssVar = hardcodedColorsToCSSVarsMap[utilName]?.[hexColor];
        if (cssVar) {
          return `var(${cssVar}, ${hexColor})`;
        }

        // Only add this util to the list of hardcoded colors if it was not defined in the
        // `hardcodedColorsToCSSVarsMap` map.
        if (!hardcodedColorsToCSSVarsMap[utilName]) {
          classesWithRawColors.push(cleanSelector);
        }
        return hexColor;
      })
  );
}

function extractRules(css, { convertColors = false } = {}) {
  const definitions = {};

  postcss.parse(css).walkRules((rule) => {
    // We skip all atrule, e.g. @keyframe, except @media queries
    if (rule.parent?.type === 'atrule' && rule.parent?.name !== 'media') {
      console.warn(`Skipping atrule of type ${rule.parent?.name}`);
      return;
    }

    // iterate over each class definition
    rule.selectors.forEach((selector) => {
      let styles = {};
      const cleanSelector = getCleanSelector(selector);

      // iterate over the properties of each class definition
      rule.nodes.forEach((node) => {
        styles[node.prop] = convertColors ? normalizeColors(node.value, cleanSelector) : node.value;

        if (isImportant(selector)) {
          styles[node.prop] += ' !important';
        }
      });

      const pseudoClass = getPseudoClass(selector);
      styles = pseudoClass
        ? {
            [pseudoClass]: styles,
          }
        : styles;
      if (rule.parent?.name === 'media') {
        styles = {
          [`@media ${rule.parent.params}`]: styles,
        };
      }
      /* merge existing definitions, because e.g.
       .class {
         width: 0;
       }
       @media(...) {
         .class {
           height: 0;
         }
       }
       needs to merged into:
       { '.class': {
         'width': 0;
         '@media(...)': {
           height: 0;
         }
       }}
      */
      definitions[cleanSelector] = { ...definitions[cleanSelector], ...styles };
    });
  });
  return definitions;
}

const oldUtilityDefinitions = extractRules(oldUtilityClasses, { convertColors: true });

// Write out all found css classes in order to run tailwind on it.
fs.writeFileSync(
  allUtilitiesFile,
  Object.keys(oldUtilityDefinitions)
    .map((clazz) => {
      return (
        // Add `gl-` prefix to all classes
        `.gl-${clazz.substring(1)}`
          // replace the escaped `\!` with !
          .replace(/\\!/g, '!')
      );
    })
    .join('\n'),
);

function normalizeCssInJSDefinition(tailwindDefinition) {
  if (!tailwindDefinition) {
    return null;
  }

  // Order property definitions by name.
  const ordered = _.pick(tailwindDefinition, Object.keys(tailwindDefinition).sort());

  return JSON.stringify(ordered, (key, value) => {
    if (typeof value === 'string') {
      // Normalize decimal values without leading zeroes
      // e.g. 0.5px and .5px
      if (value.startsWith('0.')) {
        return value.substring(1);
      }
      // Normalize 0px and 0
      if (value === '0px') {
        return '0';
      }
    }
    return value;
  });
}

postcss([
  tailwindcss({
    ...tailwindConfig,
    // We only want to generate the utils based on the fresh
    // allUtilitiesFile
    content: [allUtilitiesFile],
    // We are disabling all plugins, so that the css-to-js
    // import doesn't cause trouble.
    plugins: [],
  }),
])
  .process('@tailwind utilities;', { map: false })
  .then(({ css: tailwindClasses }) => {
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
        console.warn(`Found ${definition} in both, but they don't match:`);
        console.warn(`\tOld: ${JSON.stringify(oldUtilityDefinitions[definition])}`);
        console.warn(`\tNew: ${JSON.stringify(tailwindDefinitions[definition])}`);
        mismatches.push([
          definition,
          oldUtilityDefinitions[definition],
          tailwindDefinitions[definition],
        ]);
        delete oldUtilityDefinitions[definition];
      }
    }

    console.warn(
      `Deleted exact matches:\n\t${_.chunk(deleted, 4)
        .map((n) => n.join(' '))
        .join('\n\t')}`,
    );

    const hardcodedColors = _.pick(oldUtilityDefinitions, classesWithRawColors);
    const safeToUse = _.omit(oldUtilityDefinitions, classesWithRawColors);

    console.warn({
      exactMatches: deleted.length,
      potentialMismatches: Object.keys(mismatches).length,
      hardcodedColors: Object.keys(hardcodedColors).length,
      safeToUseLegacyUtils: Object.keys(safeToUse).length,
    });

    fs.writeFileSync(
      path.join(tempDir, './css_in_js.js'),

      [
        '/* eslint-disable no-unused-vars */',
        mismatches.length &&
          `
// The following rules are mismatches between our utility classes and
// tailwinds. So there are two rules in the old system and the new system
// with the same name, but their definitions mismatch.
// The mismatch might be minor, or major and needs to be dealt with manually
// the array below contains:
// [rule name, GitLab UI utility, tailwind utility]
const potentialMismatches = Object.fromEntries(
${JSON.stringify(mismatches, null, 2)}
);`,
        `
// The following definitions have hard-coded colors and do not use
// their var(...) counterparts. We should double-check them and fix them
// manually (e.g. the text- classes should use the text variables and not
// gray-)
const hardCodedColors = ${JSON.stringify(hardcodedColors, null, 2)};

module.exports = Object.assign({}, hardCodedColors,${JSON.stringify(safeToUse, null, 2)})
`,
      ]
        .filter(Boolean)
        .join(''),
    );

    return null;
  })
  .catch((e) => {
    console.warn(e);
    process.exitCode = 1;
  });
