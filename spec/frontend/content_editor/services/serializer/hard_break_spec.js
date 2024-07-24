import { serialize, builders } from '../../test_utils';

jest.mock('~/emoji');

const { paragraph, hardBreak } = builders;

it('correctly serializes a line break', () => {
  expect(serialize(paragraph('hello', hardBreak(), 'world'))).toBe('hello\\\nworld');
});
