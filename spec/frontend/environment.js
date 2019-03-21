/* eslint-disable import/no-commonjs */

// jest-util and jest-environment-jsdom are part of Jest
// eslint-disable-next-line import/no-extraneous-dependencies
const { ErrorWithStack } = require('jest-util');
// eslint-disable-next-line import/no-extraneous-dependencies
const JSDOMEnvironment = require('jest-environment-jsdom');

class CustomEnvironment extends JSDOMEnvironment {
  constructor(config, context) {
    super(config, context);
    Object.assign(context.console, {
      error(...args) {
        throw new ErrorWithStack(
          `Unexpected call of console.error() with:\n\n${args.join(', ')}`,
          this.error,
        );
      },

      warn(...args) {
        throw new ErrorWithStack(
          `Unexpected call of console.warn() with:\n\n${args.join(', ')}`,
          this.warn,
        );
      },
    });
  }
}

module.exports = CustomEnvironment;
