describe('security', () => {
  beforeEach(() => {
    jest.resetModules();
  });

  describe('when `nullifyWindowOpener` feature flag is disabled', () => {
    it('should not modify window.opener', async () => {
      expect(window.opener).not.toBeNull();

      await import('~/security');

      expect(window.opener).not.toBeNull();
    });
  });

  describe('when `nullifyWindowOpener` feature flag is enabled', () => {
    beforeEach(() => {
      window.gon = { features: { nullifyWindowOpener: true } };
    });

    it('should nullify window.opener', async () => {
      expect(window.opener).not.toBeNull();

      await import('~/security');

      expect(window.opener).toBeNull();
    });
  });
});
