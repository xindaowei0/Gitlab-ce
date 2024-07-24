import { serialize, builders } from '../../test_utils';

jest.mock('~/emoji');

const { paragraph, highlight } = builders;

it('correctly serializes highlight', () => {
  expect(serialize(paragraph('this is some ', highlight('highlighted'), ' text'))).toBe(
    'this is some <mark>highlighted</mark> text',
  );
});
