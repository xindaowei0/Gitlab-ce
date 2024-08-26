import { alt, lazy, many, optional, regex, seq, str } from './builders';

const whitespace = regex(/^\s+/, 'whitespace');
const token = (parser) => seq(optional(whitespace), parser).map(([, t]) => t);
// eslint-disable-next-line @gitlab/require-i18n-strings
const fieldName = token(regex(/^[a-z_][a-z0-9_]*/i, 'field name')).map((name) => ({
  type: 'FieldName',
  value: name,
}));

const string = token(regex(/^"([^"\\]|\\.)*"|'([^'\\]|\\.)*'/, 'string')).map((s) => ({
  type: 'String',
  value: s.slice(1, -1),
}));

// Helper function for parsing separated lists
const sepBy = (parser, separator) =>
  seq(parser, many(seq(separator, parser))).map(([first, rest]) => [
    first,
    ...rest.map(([, item]) => item),
  ]);

let functionCall;

const leftParen = token(str('('));
const rightParen = token(str(')'));
const comma = token(str(','));
const value = lazy(() => alt(functionCall, fieldName));
// eslint-disable-next-line @gitlab/require-i18n-strings
const functionName = token(regex(/^[a-zA-Z_][a-zA-Z0-9_]*/, 'function name'));
const functionArg = alt(fieldName, string, value);

functionCall = seq(functionName, leftParen, optional(sepBy(functionArg, comma)), rightParen).map(
  ([name, , args]) => ({
    type: 'FunctionCall',
    name,
    args,
  }),
);

const parser = sepBy(value, comma);

// Parser function
export const parseFields = (input) => {
  const result = parser.run(input);
  if (result.success) return result.value;

  throw new Error(`Parse error: Expected ${result.expected}, but got ${result.got}`);
};
