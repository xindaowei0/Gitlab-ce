import { setTestTimeout } from 'helpers/timeout';

describe('synchronous test timeout', () => {
  it('fails', () => {
    setTestTimeout(5000);

    const startDate = Date.now();
    while (Date.now() - startDate < 1000) {
      // wait
    }
  });
});
