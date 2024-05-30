#!/usr/bin/env node

/* eslint-disable import/extensions */
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import {
  extractRules,
  loadCSSFromFile,
  normalizeCssInJSDefinition,
} from './lib/tailwind_migration.mjs';
import { convertUtilsToCSSInJS } from './tailwind_all_the_way.mjs';

const tailwindEquivalents = JSON.parse(
  await fs.readFile(
    path.resolve(path.dirname(fileURLToPath(import.meta.url)), './tailwind_equivalents.json'),
    { encoding: 'utf8' },
  ),
);

const mismatchAllowList = {
  'gl-border-top-0': {
    legacy: {
      'border-top': '0',
    },
    tailwind: {
      'border-top-width': '0',
    },
  },
  'gl-border-top-0!': {
    legacy: {
      'border-top': '0 !important',
    },
    tailwind: {
      'border-top-width': '0 !important',
    },
  },
  'gl-border-bottom-0': {
    legacy: {
      'border-bottom': '0',
    },
    tailwind: {
      'border-bottom-width': '0',
    },
  },
  'gl-border-bottom-0!': {
    legacy: {
      'border-bottom': '0 !important',
    },
    tailwind: {
      'border-bottom-width': '0 !important',
    },
  },
  'gl-text-black-normal': {
    legacy: {
      color: 'var(--gray-900, #333)',
    },
    tailwind: {
      color: 'var(--gray-900, #333238)',
    },
  },
  'gl-text-black-normal!': {
    legacy: {
      color: 'var(--gray-900, #333) !important',
    },
    tailwind: {
      color: 'var(--gray-900, #333238) !important',
    },
  },
  'gl-shadow-none!': {
    legacy: {
      'box-shadow': 'none !important',
    },
    tailwind: {
      '--tw-shadow': '0 0 #0000 !important',
      '--tw-shadow-colored': '0 0 #0000 !important',
      'box-shadow':
        'var(--tw-ring-offset-shadow, 0 0 #0000), var(--tw-ring-shadow, 0 0 #0000), var(--tw-shadow) !important',
    },
  },
  'gl-flex-basis-third': {
    legacy: {
      'flex-basis': '33%',
    },
    tailwind: {
      'flex-basis': '33.333333%',
    },
  },
  'gl-flex-basis-two-thirds': {
    legacy: {
      'flex-basis': '66%',
    },
    tailwind: {
      'flex-basis': '66.666667%',
    },
  },
  'gl-text-decoration-underline': {
    legacy: {
      'text-decoration': 'underline',
    },
    tailwind: {
      'text-decoration-line': 'underline',
    },
  },
  'gl-hover-text-decoration-underline': {
    legacy: {
      '&:hover:': {
        'text-decoration': 'underline',
      },
    },
    tailwind: {
      '&:hover:': {
        'text-decoration-line': 'underline',
      },
    },
  },
  'gl-translate-y-n100': {
    legacy: {
      transform: 'translateY(-100%)',
    },
    tailwind: {
      '--tw-translate-y': '-100%',
      transform:
        'translate(var(--tw-translate-x), var(--tw-translate-y)) rotate(var(--tw-rotate)) skewX(var(--tw-skew-x)) skewY(var(--tw-skew-y)) scaleX(var(--tw-scale-x)) scaleY(var(--tw-scale-y))',
    },
  },
  'gl-transition-duration-slow': {
    legacy: {
      'transition-duration': '.4s',
    },
    tailwind: {
      'transition-duration': '400ms',
    },
  },
  'gl-transition-duration-medium': {
    legacy: {
      'transition-duration': '.2s',
    },
    tailwind: {
      'transition-duration': '200ms',
    },
  },
  'gl-overflow-wrap-anywhere': {
    legacy: {
      'overflow-wrap': 'anywhere',
    },
    tailwind: {
      'overflow-wrap': 'anywhere',
      'word-break': 'normal',
    },
  },
  'gl-word-break-word': {
    legacy: {
      'word-break': 'break-word',
    },
    tailwind: {
      'overflow-wrap': 'anywhere',
      'word-break': 'normal',
    },
  },
  'gl-transition-medium': {
    legacy: {
      transition: 'all 0.2s ease',
    },
    tailwind: {
      'transition-duration': '200ms',
      'transition-property': 'all',
      'transition-timing-function': 'ease',
    },
  },
};

await convertUtilsToCSSInJS({
  additionalUtilities: Object.values(tailwindEquivalents).filter((clazz) => clazz !== null),
});

const tailwind = extractRules(loadCSSFromFile('app/assets/builds/tailwind.css'), {
  getCleanSelectorFn: (selector) => {
    return selector
      .replace('.', '')
      .replace('\\:', ':')
      .replace(':hover', '')
      .replace(':focus', '')
      .replace('\\!', '!')
      .replace(/w-(\d)\\\/(\d)/, 'w-$1/$2')
      .replace(/basis-(\d)\\\/(\d)/, 'basis-$1/$2');
  },
  getPseudoClassFn: (selector) => {
    const [, ...state] = selector.split(/:(hover|focus)/);
    return state.length ? `&:${state.join(':')}` : '';
  },
});

const mismatches = Object.entries(tailwindEquivalents).reduce(
  (accumulator, [legacyUtil, tailwindUtil]) => {
    if (tailwindUtil === null) {
      return accumulator;
    }

    if (
      normalizeCssInJSDefinition(tailwind[legacyUtil]) ===
      normalizeCssInJSDefinition(tailwind[tailwindUtil])
    ) {
      return accumulator;
    }

    const allowedMismatch = mismatchAllowList[legacyUtil];
    if (
      allowedMismatch &&
      JSON.stringify(allowedMismatch.legacy) === normalizeCssInJSDefinition(tailwind[legacyUtil]) &&
      JSON.stringify(allowedMismatch.tailwind) ===
        normalizeCssInJSDefinition(tailwind[tailwindUtil])
    ) {
      return accumulator;
    }

    return {
      ...accumulator,
      [legacyUtil]: tailwindUtil,
    };
  },
  {},
);

if (Object.keys(mismatches).length) {
  console.log('The following utils do not match their listed Tailwind equivalent:\n');
  console.log(mismatches);
} else {
  console.log('All utils match their listed Tailwind equivalent.');
}
