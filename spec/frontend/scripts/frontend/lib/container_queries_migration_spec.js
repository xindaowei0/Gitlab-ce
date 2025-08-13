/* eslint-disable import/extensions */
import {
  migrateCSSUtils,
  migrateMediaQueries,
} from '../../../../../scripts/frontend/lib/container_queries_migration.mjs';

describe('migrateCSSUtils', () => {
  it('replaces Bootstrap responsive column utils with their container queries equivalent', () => {
    const input = 'col-12 col-sm-9 col-md-6 col-lg-3 col-xl-2';
    const output = 'gl-col-12 gl-col-sm-9 gl-col-md-6 gl-col-lg-3 gl-col-xl-2';

    expect(migrateCSSUtils(input)).toBe(output);
  });

  it('replaces Bootstrap utils with their Tailwind equivalent', () => {
    const input = 'visible flex-xl-nowrap';
    const output = '!gl-visible @xl/main:!gl-flex-nowrap';

    expect(migrateCSSUtils(input)).toBe(output);
  });

  it('replaces Tailwind media query utils with their container query equivalent', () => {
    const input = '<div class="sm:gl-max-w-6/12 lg:gl-hidden">';
    const output = '<div class="@sm/main:gl-max-w-6/12 @lg/main:gl-hidden">';

    expect(migrateCSSUtils(input)).toBe(output);
  });

  it.each([
    '{ visible: true }',
    '<my-component :invisible="true">',
    '<div class="custom-rounded">',
  ])("does not replace strings that aren't CSS utils (eg '%s')", (input) => {
    expect(migrateCSSUtils(input)).toBe(input);
  });
});

describe('migrateMediaQueries', () => {
  it.each`
    input                                      | output
    ${'@include media-breakpoint-up(md)'}      | ${'@include main-container-width-up(md)'}
    ${'@include media-breakpoint-down(md)'}    | ${'@include main-container-width-down(lg)'}
    ${'@include gl-media-breakpoint-up(md)'}   | ${'@include main-container-width-up(md)'}
    ${'@include gl-media-breakpoint-down(md)'} | ${'@include main-container-width-down(md)'}
    ${'@media (min-width: $breakpoint-md)'}    | ${'@include main-container-width-up(md)'}
    ${'@media (max-width: $breakpoint-md)'}    | ${'@include main-container-width-down(md)'}
    ${'@media (min-width: 420px)'}             | ${'@container main (width > 420px)'}
    ${'@media (max-width: 420px)'}             | ${'@container main (width < 420px)'}
  `('rewrites $input to $output', ({ input, output }) => {
    expect(migrateMediaQueries(input)).toBe(output);
  });
});
