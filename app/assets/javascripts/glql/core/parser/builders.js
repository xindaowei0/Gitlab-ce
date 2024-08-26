const success = (value, rest) => ({ success: true, value, rest });
const error = (expected, got) => ({ success: false, expected, got });

export const Parser = (parserFn) => ({
  run: parserFn,
  map(fn) {
    return Parser((input) => {
      const result = this.run(input);
      return result.success ? success(fn(result.value), result.rest) : result;
    });
  },
  chain(fn) {
    return Parser((input) => {
      const result = this.run(input);
      return result.success ? fn(result.value).run(result.rest) : result;
    });
  },
});

export const str = (s) =>
  Parser((input) =>
    input.startsWith(s) ? success(s, input.slice(s.length)) : error(s, input.slice(0, s.length)),
  );

export const regex = (re, description) =>
  Parser((input) => {
    const match = input.match(re);
    return match && match.index === 0
      ? success(match[0], input.slice(match[0].length))
      : error(description, input.slice(0, 10));
  });

export const seq = (...parsers) =>
  Parser((input) => {
    const results = [];
    let currentInput = input;
    for (const parser of parsers) {
      const result = parser.run(currentInput);
      if (!result.success) return result;
      results.push(result.value);
      currentInput = result.rest;
    }
    return success(results, currentInput);
  });

export const alt = (...parsers) =>
  Parser((input) => {
    for (const parser of parsers) {
      const result = parser.run(input);
      if (result.success) return result;
    }
    return {
      success: false,
      // eslint-disable-next-line @gitlab/require-i18n-strings
      expected: 'one of the alternatives',
      got: input.slice(0, 10),
    };
  });

export const many = (parser) =>
  Parser((input) => {
    const results = [];
    let currentInput = input;
    for (;;) {
      const result = parser.run(currentInput);
      if (!result.success) break;
      results.push(result.value);
      currentInput = result.rest;
    }
    return success(results, currentInput);
  });

export const optional = (parser) =>
  alt(
    parser,
    Parser((input) => success(null, input)),
  );

export const lazy = (parserThunk) => Parser((input) => parserThunk().run(input));
