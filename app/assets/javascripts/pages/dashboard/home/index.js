(async () => {
  const { default: initHomepage } = await import('~/homepage/index');
  initHomepage();
})();
