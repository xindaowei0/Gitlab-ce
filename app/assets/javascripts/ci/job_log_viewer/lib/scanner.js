import { AnsiEvaluator } from './ansi_evaluator';

const SECTION_PREFIX = 'section_';
const SECTION_START = 'start';
const SECTION_END = 'end';
const SECTION_SEPARATOR = ':';

const ANSI_ESC = '\u001b';
const ANSI_SHIFT_IN = '\u000f';
const ANSI_SHIFT_OUT = '\u000e';
const CR_LINE_ENDING = '\r';

const CHARACTER_SETS = {
  // DEC Special Graphics
  '0': (text) => {
    const set = {
      '`': '◆', 'a': '▒', 'b': '␉', 'c': '␌', 'd': '␍', 'e': '␊', 'f': '°', 'g': '±',
      'h': '␤', 'i': '␋', 'j': '┘', 'k': '┐', 'l': '┌', 'm': '└', 'n': '┼', 'o': '⎺',
      'p': '⎻', 'q': '─', 'r': '⎼', 's': '⎽', 't': '├', 'u': '┤', 'v': '┴', 'w': '┬',
      'x': '│', 'y': '≤', 'z': '≥', '{': 'π', '|': '≠', '}': '£', '~': '·',
    };

    return text.split('').map(char => set[char] || char).join('');
  },
  // UK ASCII
  'A': (text) => { return text.replaceAll('#', '£') },
  // US ASCII
  'B': (text) => { return text },
}

const parseSection = (input, offset) => {
  const from = offset;
  let to = offset;

  for (; to < input.length; to += 1) {
    const c = input[to];

    // if we find CR, indicates ending of section line
    if (c === CR_LINE_ENDING) {
      to += 1;
      break;
    }
  }

  const section = input
    .slice(from, to)
    .split(SECTION_SEPARATOR)
    .map((s) => s.trim());
  if (section.length === 3) {
    return [section, to];
  }

  return [null, to];
};

const parseSectionOptions = (optionsStr = '') => {
  return optionsStr.split(',').reduce((acc, option) => {
    const [key, value] = option.split('=');
    return {
      ...acc,
      [key]: value,
    };
  }, {});
};

const parseAnsi = (input, offset) => {
  const from = offset;
  let to = offset;

  // find any number of parameter bytes (0x30-0x3f)
  for (; to < input.length; to += 1) {
    const c = input.charCodeAt(to);
    if (!(c >= 0x30 && c <= 0x3f)) {
      break;
    }
  }

  // any number of intermediate bytes (0x20–0x2f)
  for (; to < input.length; to += 1) {
    const c = input.charCodeAt(to);
    if (!(c >= 0x20 && c <= 0x2f)) {
      break;
    }
  }

  // single final byte (0x40–0x7e)
  const c = input.charCodeAt(to);
  if (c >= 0x40 && c <= 0x7e) {
    to += 1;
  }

  return [input.slice(from, to), to];
};

export default class {
  constructor() {
    this.ansi = new AnsiEvaluator();
    this.content = [];
    this.sections = [];

    // the current graphic set defaults to 0
    this.graphicsetIndex = 0;

    // all character sets default to US ASCII
    this.graphicsets = ['B', 'B', 'B', 'B'];
  }

  scan(input) {
    let start = 0;
    let offset = 0;

    while (offset < input.length) {
      if (input.startsWith(ANSI_ESC, offset)) {
        this.append(input.slice(start, offset));

        const c1 = input[offset+ANSI_ESC.length];

        switch (c1) {
          case '[': { // CSI
            let op;
            [op, offset] = parseAnsi(input, offset + ANSI_ESC.length + 1);

            this.ansi.evaluate(op);

            start = offset;
            break;
          }

          case 'N':
          case 'O': { // Single Shift 2, 3 (SS2, SS3)
            if (input.length < offset + ANSI_ESC.length + 2) {
              break;
            }

            offset += ANSI_ESC.length + 1;

            const current = this.graphicsetIndex;
            const idx = {'N': 2, 'O': 3}[c1];

            // temporarily set index and append
            this.graphicsetIndex = idx;
            this.append(input[offset]);
            this.graphicsetIndex = current;

            offset += 1;
            start = offset;
            break;
          }

          case '(':
          case ')':
          case '*':
          case '+': { // designate character set (G0, G1, G2, G3)
            if (input.length < offset + ANSI_ESC.length + 2) {
              break;
            }

            offset += ANSI_ESC.length + 1;
            const idx = {'(': 0, ')': 1, '*': 2, '+': 3}[c1];

            if (input[offset] in CHARACTER_SETS) {
              this.graphicsets[idx] = input[offset];
            }

            offset += 1;
            start = offset;
            break;
          }

          default:
            offset += 1;
        }
      } else if (input.startsWith(ANSI_SHIFT_IN, offset)) {
        offset += 1;
        start = offset;
        this.graphicsetIndex = 1;
      } else if (input.startsWith(ANSI_SHIFT_OUT, offset)) {
        offset += 1;
        start = offset;
        this.graphicsetIndex = 0;
      } else if (input.startsWith(SECTION_PREFIX, offset)) {
        this.append(input.slice(start, offset));

        let section;
        [section, offset] = parseSection(input, offset + SECTION_PREFIX.length);

        if (section !== null) {
          this.handleSection(section[0], section[1], section[2]);
        }

        start = offset;
      } else {
        offset += 1;
      }
    }

    this.append(input.slice(start, offset));

    const { content } = this;
    this.content = [];

    const section = this.sections[this.sections.length - 1];

    if (section?.start) {
      section.start = false;
      // returns a header line, which can toggle other lines
      return {
        header: section.name,
        options: section.options,
        sections: this.sections.map(({ name }) => name).slice(0, -1),
        content,
      };
    }

    return {
      sections: this.sections.map(({ name }) => name),
      content,
    };
  }

  append(line) {
    const parts = line.split(CR_LINE_ENDING).filter(Boolean);
    const text = parts[parts.length - 1];

    if (!text) {
      return;
    }

    this.content.push({
      style: this.ansi.getClasses(),
      text: CHARACTER_SETS[this.graphicsets[this.graphicsetIndex]](text),
    });
  }

  handleSection(type, time, name) {
    switch (type) {
      case SECTION_START: {
        const section = { name, time, start: true };

        // Find options of a section with shape: section_name[key=value]
        const optsFrom = name.indexOf('[');
        const optsTo = name.lastIndexOf(']');
        if (optsFrom > 0 && optsTo > optsFrom) {
          section.name = name.substring(0, optsFrom);
          section.options = parseSectionOptions(name.substring(optsFrom + 1, optsTo));
        }

        this.sections.push(section);
        break;
      }
      case SECTION_END: {
        if (this.sections.length === 0) {
          return;
        }

        const section = this.sections[this.sections.length - 1];
        if (section.name === name) {
          const duration = time - section.time;
          this.content.push({ section: name, duration });
          this.sections.pop();
        }
        break;
      }
      default:
    }
  }
}
