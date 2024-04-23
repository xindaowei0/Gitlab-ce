/**
 * capture anything starting with http:// or https://
 *   https?:\/\/
 *
 * up until a disallowed character or whitespace
 *  [^"<>()\\^`{|}\s]+
 *
 * and a disallowed character or whitespace, including non-ending chars .,:;!?
 *  [^"<>()\\^`{|}\s.,:;!?]
 *
 * and matches any position in the string that is not immediately preceded by
 * an opening or closing square bracket
 *  [[\]]
 */

export const splitLinkRegex = /(https?:\/\/[^"<>()\\^`{|}\s]+[^"<>()\\^`{|}\s.,:;!?])(?<![[\]])/g;

/**
 * capture anything starting with http:// or https://
 *   https?:\/\/
 *
 * Left side of the OR comparison, for the first capture group check for valid words, dashes and dots (-), e.g.
 * example.
 *
 * Check for the domain name is a valid word and if it includes colon (for IPv4 addresses), e.g.
 *
 * example OR
 * :3000
 *
 * Final capture group checks for valid subdirectory names, e.g.
 *
 * /foo
 * /foo/bar
 *
 * Right side of the OR comparison checks for valid IPv6 addresses, the must include the square brackets, same as a browser. e.g.
 * [1762:0:0:0:0:B03:1:AF18]
 *
 * Finally for either side of the OR comparison, query parameters are checked for validity. This is skipping reserved delimiters
 * from https://datatracker.ietf.org/doc/html/rfc3986#section-2.2
 */

export const validLinkRegex = /http(s)?:\/\/([\w-]+\.)+[\w-:]+(\/)?[.a-z0-9/-]+\??[^"<>()\\^`{|}\s.,:;!?[\]]*|http(s)?:\/\/\[(?:[A-F0-9]{1,4}:){7}[A-F0-9]{1,4}\](\/)?[.a-z0-9/-]+\??[^"<>()\\^`{|}\s.,:;!?[\]]*/g;

export default { splitLinkRegex, validLinkRegex };
