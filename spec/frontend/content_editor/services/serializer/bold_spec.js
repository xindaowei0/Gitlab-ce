import { serialize, builders } from '../../test_utils';

jest.mock('~/emoji');

const { paragraph, bold } = builders;

it('correctly serializes bold', () => {
  expect(serialize(paragraph(bold('bold')))).toBe('**bold**');
});
