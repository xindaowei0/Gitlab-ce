import { serialize, builders } from '../../test_utils';

jest.mock('~/emoji');

const { paragraph, italic } = builders;

it('correctly serializes italics', () => {
  expect(serialize(paragraph(italic('italics')))).toBe('_italics_');
});
