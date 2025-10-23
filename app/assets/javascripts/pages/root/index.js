// The root_url now renders the personal homepage.
// The homepage is initialized below.

(async () => {
  const { default: initHomepage } = await import('~/homepage/index');
  initHomepage();
})();
