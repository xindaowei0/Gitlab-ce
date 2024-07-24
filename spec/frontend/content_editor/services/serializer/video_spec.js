import { serialize, builders } from '../../test_utils';

jest.mock('~/emoji');

const { paragraph, video } = builders;

it('correctly serializes video', () => {
  expect(serialize(paragraph(video({ alt: 'video', canonicalSrc: 'video.mov' })))).toBe(
    `![video](video.mov)`,
  );
});
