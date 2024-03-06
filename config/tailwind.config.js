const plugin = require('tailwindcss/plugin');
const tailwindDefaults = require('@gitlab/ui/tailwind.defaults');
const utilities = require('./helpers/tailwind/css_in_js');

/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    process.argv.includes('--only-used') ? 'false' : './config/helpers/tailwind/all_utilities.haml',
    './{ee,jh,}/app/assets/javascripts/**/*.{vue,js}',
    '!./app/assets/javascripts/locale/',
    './{ee,jh,}/app/helpers/**/*.rb',
    './{ee,jh,}/app/components/**/*.{haml,rb}',
    './{ee,jh,}/app/views/**/*.haml',
    './node_modules/@gitlab/ui/dist/**/*.{vue,js}',
  ],
  presets: [tailwindDefaults],
  blocklist: [
    // Prevents an irrelevant util from being generated.
    // In the long run, we'll look into disabling arbitrary values altogether, which should prevent
    // this from happening. For now, we are simply blocking the only problematic occurrence.
    '[link:page-slug]',
  ],
  corePlugins: {
    /*
    Our lineClamp also sets white-space: normal, which tailwind doesn't do, maybe we are okay?
     */
    lineClamp: false,
    /*
    This is a rather tricky one, which need might migration beforehand... or extending the theme...
    We set shorthands, e.g. border-t: solid 1px #dcdcde
    Tailwind just sets: border-top-width 1px
     */
    borderWidth: false,
    /*
    Our opacity scale is 0 to 10, tailwind is 0, 100
    So:
    opacity-5 => opacity-50
    opacity-10 => opacity-100
     */
    opacity: false,
    /*
    outline-none in tailwind is 2px solid transparent, we have outline: none

    I assume that tailwind has it's reasons, and we probably could enable it
    after a UX check
     */
    outlineStyle: false,
    /*
    Our outline-0 removes the complete outline, while tailwind just sets the width to 0.
    Maybe compatible?
     */
    outlineWidth: false,
    /* We set background: none, Tailwind background-image: none...
    Probably compatible enough?
    We could also extend the theme, so that we use background: none in tailwind
    *  */
    backgroundImage: false,
  },
  theme: {
    // These extends probably should be moved to GitLab UI:
    extend: {
      borderRadius: {
        // Tailwind gl-rounded-full is 9999px
        full: '50%',
      },
      boxShadow: {
        none: 'none',
        // TODO: I don't think we have a --t-gray matching class... --t-gray-a-24 seems close
        DEFAULT: '0 1px 4px 0 rgba(#000, 0.3)',
        sm: '0 1px 2px var(--t-gray-a-08, #1f1e2414)',
        md: '0 2px 8px var(--t-gray-a-16, #1f1e2429), 0 0 2px var(--t-gray-a-16, #1f1e2429)',
        lg: '0 4px 12px var(--t-gray-a-16, #1f1e2429), 0 0 4px var(--t-gray-a-16, #1f1e2429)',
      },
    },
  },
  plugins: [
    plugin(({ addUtilities }) => {
      addUtilities(utilities);
    }),
  ],
};
