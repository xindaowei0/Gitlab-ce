describe('synchronous test timeout', () => {
  it('fails', () => {
    jest.setTimeout(5000);

    const startDate = Date.now();
    while (Date.now() - startDate < 1000) {
      // wait
    }
  });
});
