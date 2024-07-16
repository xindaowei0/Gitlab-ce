import { validateInfoSectionItemsProp } from '~/performance_bar/utils';

describe('validateInfoSectionItemsProp', () => {
  it.each`
    arg                                                         | expectedValue | desc
    ${undefined}                                                | ${true}       | ${'undefined'}
    ${[]}                                                       | ${true}       | ${'an empty array'}
    ${[{}]}                                                     | ${false}      | ${'an array of empty objects'}
    ${[{ property: 'text' }]}                                   | ${false}      | ${'an array of objects with only the property key'}
    ${[{ value: 'text' }]}                                      | ${false}      | ${'an array of objects with only the value key'}
    ${[{ property: 'text', value: 'value' }]}                   | ${true}       | ${'a valid array'}
    ${[{ property: 'text', value: 'value', additional: 'ok' }]} | ${true}       | ${'a valid array with additonal keys'}
  `('When the argument is $desc it returns $expectedValue', ({ arg, expectedValue }) => {
    expect(validateInfoSectionItemsProp(arg)).toBe(expectedValue);
  });
});
