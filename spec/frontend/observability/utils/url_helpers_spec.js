import {
  buildIframeUrl,
  extractTargetPath,
} from '../../../../app/assets/javascripts/observability/utils/url_helpers';

describe('URL Helper Utilities', () => {
  describe('buildIframeUrl', () => {
    it('combines relative paths with base URL', () => {
      expect(buildIframeUrl('/dashboards', 'https://example.com')).toBe(
        'https://example.com/dashboards',
      );

      expect(buildIframeUrl('/dashboards/123/metrics', 'https://example.com')).toBe(
        'https://example.com/dashboards/123/metrics',
      );
    });

    it('preserves query parameters and fragments', () => {
      expect(buildIframeUrl('/dashboards?tab=metrics', 'https://example.com')).toBe(
        'https://example.com/dashboards?tab=metrics',
      );

      expect(buildIframeUrl('/dashboards#overview', 'https://example.com')).toBe(
        'https://example.com/dashboards#overview',
      );
    });

    it('handles absolute URLs by using them directly', () => {
      expect(buildIframeUrl('https://other.com/absolute', 'https://example.com')).toBe(
        'https://other.com/absolute',
      );
    });

    it('handles base URLs with existing paths and ports', () => {
      expect(buildIframeUrl('/dashboards', 'https://example.com/base')).toBe(
        'https://example.com/dashboards',
      );

      expect(buildIframeUrl('/dashboards', 'https://example.com:8080')).toBe(
        'https://example.com:8080/dashboards',
      );
    });

    it('handles empty and root paths', () => {
      expect(buildIframeUrl('', 'https://example.com')).toBe('https://example.com/');
      expect(buildIframeUrl('/', 'https://example.com')).toBe('https://example.com/');
    });

    it('returns base URL when URL construction fails', () => {
      const result = buildIframeUrl('invalid-path', 'invalid-base-url');

      expect(result).toBe('invalid-base-url');
    });
  });

  describe('extractTargetPath', () => {
    it('extracts pathname from combined URL', () => {
      expect(extractTargetPath('/dashboards/123/metrics', 'https://example.com')).toBe(
        '/dashboards/123/metrics',
      );

      expect(extractTargetPath('/', 'https://example.com')).toBe('/');
    });

    it('ignores query parameters and fragments', () => {
      expect(extractTargetPath('/dashboards?tab=metrics', 'https://example.com')).toBe(
        '/dashboards',
      );

      expect(extractTargetPath('/dashboards#overview', 'https://example.com')).toBe('/dashboards');
    });

    it('extracts pathname from absolute URLs', () => {
      expect(extractTargetPath('https://other.com/absolute', 'https://example.com')).toBe(
        '/absolute',
      );
    });

    it('returns original path when URL construction fails', () => {
      const result = extractTargetPath('invalid-path', 'invalid-base-url');

      expect(result).toBe('invalid-path');
    });
  });

  describe('Integration tests', () => {
    it('functions work together for complete URL processing workflow', () => {
      const basePath = '/metrics/dashboard';
      const baseUrl = 'https://observability.example.com:8080';

      const iframeUrl = buildIframeUrl(basePath, baseUrl);
      const targetPath = extractTargetPath(basePath, baseUrl);

      expect(iframeUrl).toBe('https://observability.example.com:8080/metrics/dashboard');
      expect(targetPath).toBe('/metrics/dashboard');
    });

    it('handles error scenarios gracefully across all functions', () => {
      const invalidBase = 'invalid-base-url';
      const validPath = '/test';

      const iframeUrl = buildIframeUrl(validPath, invalidBase);
      const targetPath = extractTargetPath(validPath, invalidBase);

      expect(iframeUrl).toBe(invalidBase);
      expect(targetPath).toBe(validPath);
    });
  });
});
