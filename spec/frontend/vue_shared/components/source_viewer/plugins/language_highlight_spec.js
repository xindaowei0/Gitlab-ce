import { highlightContent } from '~/vue_shared/components/source_viewer/plugins/language_highlight';

describe('highlightContent function', () => {
  it('should highlight content with a valid language', async () => {
    const rawContent = 'console.log("Hello, world!");';
    const lang = 'ruby';

    const highlightedContent = await highlightContent(lang, rawContent);
    expect(highlightedContent).toContain(
      'console.log(<span class="hljs-string">&quot;Hello, world!&quot;</span>);',
    );
  });

  it('should handle invalid language gracefully', async () => {
    const rawContent = 'console.log("Hello, world!");';
    const lang = 'invalidlanguage';

    const highlightedContent = await highlightContent(lang, rawContent);
    expect(highlightedContent).toBeUndefined(); // or expect empty string based on implementation
  });

  it('should handle empty content', async () => {
    const rawContent = '';
    const lang = 'ruby';

    const highlightedContent = await highlightContent(lang, rawContent);
    expect(highlightedContent).toBe(''); // or expect empty string based on implementation
  });
});
