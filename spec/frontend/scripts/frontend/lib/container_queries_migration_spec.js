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

  it.each`
    input              | output
    ${'border-0'}      | ${'!gl-border-0'}
    ${'order-1'}       | ${'gl-order-1'}
    ${'order-md-1'}    | ${'gl-order-md-1'}
    ${'col-lg-auto'}   | ${'gl-col-lg-auto'}
    ${'row-cols-2'}    | ${'gl-row-cols-2'}
    ${'row-cols-md-0'} | ${'gl-row-cols-md-0'}
    ${'offset-2'}      | ${'gl-offset-2'}
    ${'offset-sm-2'}   | ${'gl-offset-sm-2'}
    ${'no-gutters'}    | ${'gl-no-gutters'}
  `('replaces Bootstrap grid util $input with $output', ({ input, output }) => {
    expect(migrateCSSUtils(input)).toBe(output);
  });

  it('replaces Bootstrap utils with their Tailwind MQ and CQ equivalents', () => {
    const input = 'visible flex-xl-nowrap';
    const output = 'visible xl:!gl-flex-nowrap @xl/panel:!gl-flex-nowrap';

    expect(migrateCSSUtils(input)).toBe(output);
  });

  it('adds Tailwind CQ utils to MQ utils', () => {
    const input = '<div class="sm:gl-max-w-6/12 lg:gl-hidden">';
    const output =
      '<div class="@sm/panel:gl-max-w-6/12 sm:gl-max-w-6/12 @lg/panel:gl-hidden lg:gl-hidden">';

    expect(migrateCSSUtils(input)).toBe(output);
  });

  it('handles arbitrary values in Tailwind utils', () => {
    const input =
      '<div class="lg:gl-w-[calc(100%-480px)] sm:gl-min-w-[5.2rem] md:gl-grid-cols-[repeat(2,1fr),200px,150px]">';
    const output =
      '<div class="@lg/panel:gl-w-[calc(100%-480px)] lg:gl-w-[calc(100%-480px)] @sm/panel:gl-min-w-[5.2rem] sm:gl-min-w-[5.2rem] @md/panel:gl-grid-cols-[repeat(2,1fr),200px,150px] md:gl-grid-cols-[repeat(2,1fr),200px,150px]">';

    expect(migrateCSSUtils(input)).toBe(output);
  });

  // These aren't very relevant anymore as we have disabled the related migrations for now.
  it.each([
    '{ visible: true }',
    '<my-component :invisible="true">',
    '<div class="custom-rounded">',
  ])("does not replace strings that aren't CSS utils (eg '%s')", (input) => {
    expect(migrateCSSUtils(input)).toBe(input);
  });

  it.each`
    input            | output
    ${'gl-border-1'} | ${'gl-border-1'}
  `('does not replace existing valid Tailwind classes', ({ input, output }) => {
    expect(migrateCSSUtils(input)).toBe(output);
  });
});

describe('migrateMediaQueries', () => {
  it.each`
    input                                      | output
    ${'@include media-breakpoint-up(md)'}      | ${'@include panel-container-width-up(md)'}
    ${'@include media-breakpoint-down(md)'}    | ${'@include panel-container-width-down(lg)'}
    ${'@include gl-media-breakpoint-up(md)'}   | ${'@include panel-container-width-up(md)'}
    ${'@include gl-media-breakpoint-down(md)'} | ${'@include panel-container-width-down(md)'}
    ${'@media (min-width: $breakpoint-md)'}    | ${'@include panel-container-width-up(md)'}
    ${'@media (max-width: $breakpoint-md)'}    | ${'@include panel-container-width-down(md)'}
    ${'@media (min-width: 420px)'}             | ${'@container panel (width >= 420px)'}
    ${'@media (max-width: 420px)'}             | ${'@container panel (width <= 420px)'}
  `('rewrites $input to $output', ({ input, output }) => {
    expect(migrateMediaQueries(input)).toBe(output);
  });
});
