/* eslint-disable no-underscore-dangle */
const METHODS_TO_WATCH = ['error', 'warn'];

class ConsoleWatcher {
  constructor(console, { ignores = [] } = {}) {
    this._console = console;
    this._ignores = ignores;
    this._calls = [];
    this._original = {};
    this._isWatching = true;

    METHODS_TO_WATCH.forEach((key) => {
      const originalFn = console[key];

      this._original[key] = originalFn;

      Object.assign(console, {
        [key]: (...args) => {
          if (this._isWatching) {
            this._calls.push([key, ...args]);
          }

          originalFn(...args);
        },
      });
    });
  }

  dispose() {
    Object.entries(this._original).forEach(([key, fn]) => {
      Object.assign(this._console, { [key]: fn });
    });
  }

  start() {
    this._isWatching = true;
  }

  stop() {
    this._isWatching = false;
  }

  getIgnores() {
    return this._ignores;
  }

  setIgnores(ignores) {
    this._ignores = ignores;
  }

  forgetCalls() {
    this._calls = [];
  }

  getCalls() {
    const { _calls: calls, _ignores: ignores } = this;

    return calls.filter(([...args]) => {
      const callStr = args.map(String).join();
      const shouldIgnore = ignores.some((ignoreMsg) => callStr.includes(ignoreMsg));

      return !shouldIgnore;
    });
  }
}

/**
 *
 * @param {Console} console - the instnace of Console to setup watchers.
 * @param {Object} options - optional options to use when setting up the console watcher.
 * @param {string[]} options.ignores - list of console messages to ignore.
 * @returns
 */
export const setupConsoleWatcher = (environment, console, options) => {
  if (environment.global.jestConsoleWatcher) {
    throw new Error('jestConsoleWatcher already exists');
  }

  const consoleWatcher = new ConsoleWatcher(console, options);

  // eslint-disable-next-line no-param-reassign
  environment.global.jestConsoleWatcher = consoleWatcher;

  return consoleWatcher;
};

export const startConsoleWatching = () => global.jestConsoleWatcher.start();

export const stopConsoleWatching = () => global.jestConsoleWatcher.stop();

export const forgetConsoleCalls = () => global.jestConsoleWatcher.forgetCalls();

export const getConsoleCalls = () => global.jestConsoleWatcher.getCalls();

export const useConsoleMessageIgnores = (ignores) => {
  const origIgnores = global.jestConsoleWatcher.getIgnores();

  beforeAll(() => {
    global.jestConsoleWatcher.setIgnores(ignores);
  });

  afterAll(() => {
    global.jestConsoleWatcher.setIgnores(origIgnores);
  });
};

export const ignoreVueConsoleWarnings = () =>
  useConsoleMessageIgnores([
    'error,[Vue warn]: Missing required prop',
    'error,[Vue warn]: Invalid prop',
  ]);
