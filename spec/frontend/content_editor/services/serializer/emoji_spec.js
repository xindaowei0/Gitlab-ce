import { serialize, builders } from '../../test_utils';

jest.mock('~/emoji');

const { paragraph, emoji } = builders;

it('correctly serializes emoji', () => {
  expect(serialize(paragraph(emoji({ name: 'dog' })))).toBe(':dog:');
});
