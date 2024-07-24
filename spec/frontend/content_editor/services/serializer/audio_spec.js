import { serialize, builders } from '../../test_utils';

jest.mock('~/emoji');

const { paragraph, audio } = builders;

it('correctly serializes audio', () => {
  expect(serialize(paragraph(audio({ alt: 'audio', canonicalSrc: 'audio.mp3' })))).toBe(
    `![audio](audio.mp3)`,
  );
});
