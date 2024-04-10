import extendStore from '~/ide/stores/extend';
import terminalPlugin from '~/ide/stores/plugins/terminal';

jest.mock('~/ide/stores/plugins/terminal', () => jest.fn());

describe('ide/stores/extend', () => {
  let store;
  let el;

  beforeEach(() => {
    store = {};
    el = {};

    [terminalPlugin].forEach((x) => {
      const plugin = jest.fn();

      x.mockImplementation(() => plugin);
    });
  });

  afterEach(() => {
    terminalPlugin.mockClear();
  });

  describe('terminalPlugin', () => {
    beforeEach(() => {
      extendStore(store, el);
    });

    it('is created', () => {
      expect(terminalPlugin).toHaveBeenCalledWith(el);
    });

    it('is called with store', () => {
      expect(terminalPlugin()).toHaveBeenCalledWith(store);
    });
  });
});
